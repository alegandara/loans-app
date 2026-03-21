import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/customer.dart';
import '../models/response_api.dart';
import 'config_provider.dart';
import 'package:get_storage/get_storage.dart';

class CustomersProvider extends GetConnect {
  String get url {
    final configProvider = Get.find<ConfigProvider>();
    return configProvider.apiUrl;
  }

  String get _storageBaseUrl {
    final configProvider = Get.find<ConfigProvider>();
    return configProvider.storageBaseUrl;
  }

  /// Asegura que el cliente tenga photoUrl completo para mostrar la imagen.
  /// Si el backend solo devuelve 'photo' (ruta relativa) o photo_url relativa, construye la URL completa.
  /// Si tenemos 'photo', siempre construimos la URL con nuestro dominio configurado para evitar
  /// URLs rotas cuando el backend devuelve un dominio distinto.
  void _ensurePhotoUrl(Customer c) {
    final base = _storageBaseUrl;
    if (base.isEmpty) return;
    if (c.photo == null || c.photo!.isEmpty) {
      final current = c.photoUrl ?? '';
      if (current.startsWith('http://') || current.startsWith('https://')) return;
      if (current.isEmpty) return;
      String path = current.startsWith('/') ? current.substring(1) : current;
      c.photoUrl = path.startsWith('storage/') ? '$base/$path' : '$base/storage/$path';
      return;
    }
    String path = c.photo!.startsWith('/') ? c.photo!.substring(1) : c.photo!;
    c.photoUrl = path.startsWith('storage/') ? '$base/$path' : '$base/storage/$path';
  }

  String? _token;

  void _initializeToken() {
    _token = GetStorage().read('_token'); // Cambiado de 'token' a '_token'
    print('Token obtenido: $_token');
  }

  /// Obtiene los clientes asignados a un mensajero (cobrador).
  /// GET /api/v1/customers/by-messenger/{messengerId}
  ///
  /// La API pagina (máx. [perPage] por página). Se solicitan **todas** las páginas
  /// para no omitir clientes (p. ej. asignados pero en la página 2+).
  Future<({List<Customer> customers, int total})> getByMessengerId(
    String messengerId, {
    String? name,
    String? vat,
    int perPage = 100,
  }) async {
    _initializeToken();
    if (_token == null || _token!.isEmpty) {
      return (customers: <Customer>[], total: 0);
    }
    try {
      final allCustomers = <Customer>[];
      int totalFromApi = 0;
      int page = 1;

      while (true) {
        final queryParams = <String>[
          'per_page=$perPage',
          'page=$page',
        ];
        if (name != null && name.isNotEmpty) {
          queryParams.add('name=${Uri.encodeComponent(name)}');
        } else if (vat != null && vat.isNotEmpty) {
          queryParams.add('vat=${Uri.encodeComponent(vat)}');
        }
        final queryString = '?${queryParams.join('&')}';
        final requestUrl = '$url/customers/by-messenger/$messengerId$queryString';

        final Response response = await get(
          requestUrl,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $_token',
          },
        );

        if (response.statusCode == 404) {
          if (page == 1) return (customers: <Customer>[], total: 0);
          break;
        }
        if (response.statusCode != 200 || response.body == null) {
          if (page == 1) return (customers: <Customer>[], total: 0);
          break;
        }

        final body = response.body is Map ? response.body as Map<String, dynamic> : null;
        if (body == null || body['data'] == null) {
          if (page == 1) return (customers: <Customer>[], total: 0);
          break;
        }

        final data = body['data'] as Map<String, dynamic>?;
        if (data == null) {
          if (page == 1) return (customers: <Customer>[], total: 0);
          break;
        }

        final customersData = data['customers'];
        if (customersData == null) {
          if (page == 1) return (customers: <Customer>[], total: 0);
          break;
        }

        List dataList;
        int? lastPage;
        int currentPage = page;

        if (customersData is Map) {
          final pag = customersData as Map<String, dynamic>;
          dataList = pag['data'] is List ? pag['data'] as List : [];
          totalFromApi = (pag['total'] is num) ? (pag['total'] as num).toInt() : dataList.length;
          if (pag['last_page'] is num) {
            lastPage = (pag['last_page'] as num).toInt();
          }
          if (pag['current_page'] is num) {
            currentPage = (pag['current_page'] as num).toInt();
          }
        } else if (customersData is List) {
          dataList = customersData;
          totalFromApi = dataList.length;
        } else {
          if (page == 1) return (customers: <Customer>[], total: 0);
          break;
        }

        final batch = dataList.map((e) {
          final c = Customer.fromJson(e is Map ? e as Map<String, dynamic> : {});
          _ensurePhotoUrl(c);
          return c;
        }).toList();

        // Si la API ignora `page`, la página 2+ repetiría los mismos IDs
        if (page > 1 && batch.isNotEmpty) {
          final seen = allCustomers.map((c) => c.id).whereType<String>().toSet();
          final allDup = batch.every((c) => c.id != null && seen.contains(c.id));
          if (allDup) break;
        }

        allCustomers.addAll(batch);

        // Respuesta sin paginación (lista plana): una sola vuelta
        if (customersData is! Map) break;

        if (batch.isEmpty) break;
        if (lastPage != null && currentPage >= lastPage) break;
        if (batch.length < perPage) break;
        if (lastPage == null && totalFromApi > 0 && allCustomers.length >= totalFromApi) break;

        page++;
        if (page > 500) break;
      }

      return (customers: allCustomers, total: totalFromApi > 0 ? totalFromApi : allCustomers.length);
    } catch (e) {
      print('Error getByMessengerId: $e');
      return (customers: <Customer>[], total: 0);
    }
  }

  Future<List<Customer>> getAll({String? name, String? vat}) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      print('ERROR: Token no encontrado');
      return [];
    }
    
    try {
      // Construir query string con parámetros de búsqueda
      String queryString = '';
      if (name != null && name.isNotEmpty) {
        queryString = '?name=${Uri.encodeComponent(name)}';
      } else if (vat != null && vat.isNotEmpty) {
        queryString = '?vat=${Uri.encodeComponent(vat)}';
      }
      
      final requestUrl = '$url/customers$queryString';
      print('Haciendo petición GET a: $requestUrl');
      print('Headers: Authorization: Bearer $_token');
      if (name != null) print('Búsqueda por nombre: $name');
      if (vat != null) print('Búsqueda por VAT: $vat');
      
      Response response = await get(
        requestUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );
      
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      
      if (response.statusCode != 200) {
        print('ERROR: Status code no es 200: ${response.statusCode}');
        return [];
      }
      
      if (response.body == null) {
        print('ERROR: Response body es null');
        return [];
      }
      
      List dataList;
      if (response.body is Map) {
        print('Response es un Map: ${response.body.keys}');
        
        // Verificar si tiene la estructura de paginación
        if (response.body['data'] != null && response.body['data'] is Map) {
          print('Estructura de paginación detectada');
          Map<String, dynamic> paginationData = response.body['data'];
          
          if (paginationData['data'] != null) {
            dataList = paginationData['data'];
            print('Data de paginación encontrada: ${dataList.length} elementos');
          } else {
            print('ERROR: No se encontró data dentro de la paginación');
            return [];
          }
        } else if (response.body['data'] != null && response.body['data'] is List) {
          // Estructura simple sin paginación
          dataList = response.body['data'];
          print('Data simple encontrada: ${dataList.length} elementos');
        } else if (response.body['customers'] != null) {
          dataList = response.body['customers'];
          print('Customers encontrada: ${dataList.length} elementos');
        } else {
          print('ERROR: No se encontró data ni customers en la respuesta');
          print('Keys disponibles: ${response.body.keys}');
          return [];
        }
      } else if (response.body is List) {
        print('Response es una List: ${response.body.length} elementos');
        dataList = response.body;
      } else {
        print('ERROR: Response body no es Map ni List: ${response.body.runtimeType}');
        return [];
      }
      
      List<Customer> customers = dataList.map((e) {
        print('Procesando cliente: $e');
        final c = Customer.fromJson(e);
        _ensurePhotoUrl(c);
        return c;
      }).toList();
      
      print('Clientes procesados: ${customers.length}');
      return customers;
      
    } catch (e) {
      print('Error al obtener clientes: $e');
      print('Stack trace: ${StackTrace.current}');
      return [];
    }
  }

  Future<ResponseApi> createCustomer(Customer customer, {File? photoFile}) async {
    _initializeToken();
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }
    try {
      print('🔄 Creando cliente: ${customer.name}');
      print('📤 Foto: ${photoFile != null ? photoFile.path : "sin foto"}');
      print('🌐 URL: $url/customers');

      http.Response response;
      if (photoFile != null) {
        var request = http.MultipartRequest('POST', Uri.parse('$url/customers'));
        request.headers['Authorization'] = 'Bearer $_token';
        request.headers['Accept'] = 'application/json';
        request.fields['name'] = customer.name ?? '';
        request.fields['vat'] = customer.vat ?? '';
        request.fields['address'] = customer.address ?? '';
        request.fields['identification_type'] = customer.identificationType ?? '';
        request.fields['phone'] = customer.phone ?? '';
        request.fields['email'] = customer.email ?? '';
        request.fields['notes'] = customer.notes ?? '';
        if (customer.latitude != null) request.fields['latitude'] = customer.latitude.toString();
        if (customer.longitude != null) request.fields['longitude'] = customer.longitude.toString();
        if (customer.messengerId != null) request.fields['messenger_id'] = customer.messengerId.toString();
        final ext = photoFile.path.split('.').last.toLowerCase();
        if (!['jpg', 'jpeg', 'png', 'webp'].contains(ext)) {
          return ResponseApi(success: false, message: 'La foto debe ser jpg, jpeg, png o webp');
        }
        request.files.add(await http.MultipartFile.fromPath(
          'photo',
          photoFile.path,
          filename: 'photo.$ext',
        ));
        var streamedResponse = await request.send();
        response = await http.Response.fromStream(streamedResponse);
      } else {
        final formData = FormData({
          'name': customer.name ?? '',
          'vat': customer.vat ?? '',
          'address': customer.address ?? '',
          if (customer.latitude != null) 'latitude': customer.latitude.toString(),
          if (customer.longitude != null) 'longitude': customer.longitude.toString(),
          'identification_type': customer.identificationType ?? '',
          'phone': customer.phone ?? '',
          'email': customer.email ?? '',
          'notes': customer.notes ?? '',
          if (customer.messengerId != null) 'messenger_id': customer.messengerId.toString(),
        });
        Response res = await post('$url/customers', formData, headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        });
        response = http.Response(res.body?.toString() ?? '{}', res.statusCode ?? 0);
      }

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.body.isEmpty) {
        return ResponseApi(success: false, message: 'No se pudo ejecutar la petición');
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return ResponseApi.fromJson(body);
    } catch (e) {
      print('❌ Error creando cliente: $e');
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  Future<ResponseApi> updateCustomer(Customer customer, {File? photoFile}) async {
    _initializeToken();
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }
    try {
      print('🔄 Actualizando cliente: ${customer.id}');
      print('📤 Foto: ${photoFile != null ? photoFile.path : "sin foto"}');
      print('🌐 URL: $url/customers/${customer.id}');

      http.Response response;
      if (photoFile != null) {
        final ext = photoFile.path.split('.').last.toLowerCase();
        if (!['jpg', 'jpeg', 'png', 'webp'].contains(ext)) {
          return ResponseApi(success: false, message: 'La foto debe ser jpg, jpeg, png o webp');
        }
        // Leer bytes para evitar problemas con archivos temporales del image_picker
        final bytes = await photoFile.readAsBytes();
        if (bytes.isEmpty) {
          return ResponseApi(success: false, message: 'No se pudo leer la imagen seleccionada');
        }
        final contentType = MediaType('image', ext == 'jpg' ? 'jpeg' : ext);
        var request = http.MultipartRequest('POST', Uri.parse('$url/customers/${customer.id}'));
        request.headers['Authorization'] = 'Bearer $_token';
        request.headers['Accept'] = 'application/json';
        // _method primero para method spoofing de Laravel (PUT con multipart)
        request.fields['_method'] = 'PUT';
        request.fields['name'] = customer.name ?? '';
        request.fields['vat'] = customer.vat ?? '';
        request.fields['address'] = customer.address ?? '';
        request.fields['identification_type'] = customer.identificationType ?? '';
        request.fields['phone'] = customer.phone ?? '';
        request.fields['email'] = customer.email ?? '';
        request.fields['notes'] = customer.notes ?? '';
        if (customer.latitude != null) request.fields['latitude'] = customer.latitude.toString();
        if (customer.longitude != null) request.fields['longitude'] = customer.longitude.toString();
        request.files.add(http.MultipartFile.fromBytes(
          'photo',
          bytes,
          filename: 'photo.$ext',
          contentType: contentType,
        ));
        print('📤 Enviando foto: ${bytes.length} bytes, tipo: $contentType');
        var streamedResponse = await request.send();
        response = await http.Response.fromStream(streamedResponse);
      } else {
        final formData = FormData({
          'name': customer.name ?? '',
          'vat': customer.vat ?? '',
          'address': customer.address ?? '',
          if (customer.latitude != null) 'latitude': customer.latitude.toString(),
          if (customer.longitude != null) 'longitude': customer.longitude.toString(),
          'identification_type': customer.identificationType ?? '',
          'phone': customer.phone ?? '',
          'email': customer.email ?? '',
          'notes': customer.notes ?? '',
          '_method': 'PUT',
        });
        Response res = await post('$url/customers/${customer.id}', formData, headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        });
        print('📥 Status Code: ${res.statusCode}');
        print('📥 Response Body: ${res.body}');
        // GetConnect devuelve body ya decodificado como Map; no usar toString() (genera JSON inválido)
        Map<String, dynamic> body;
        if (res.body is Map) {
          body = Map<String, dynamic>.from(res.body as Map);
        } else if (res.bodyString != null && res.bodyString!.isNotEmpty) {
          body = jsonDecode(res.bodyString!) as Map<String, dynamic>;
        } else {
          return ResponseApi(success: false, message: 'No se pudo ejecutar la petición');
        }
        final responseApi = ResponseApi.fromJson(body);
        if ((res.statusCode ?? 0) == 422 && body['errors'] is Map) {
          final errors = body['errors'] as Map<String, dynamic>;
          if (errors['photo'] != null) {
            final photoErrors = errors['photo'];
            final msg = photoErrors is List && photoErrors.isNotEmpty
                ? photoErrors.first.toString()
                : photoErrors.toString();
            return ResponseApi(success: false, message: 'Foto: $msg');
          }
        }
        return responseApi;
      }

      // Rama con foto: response es http.Response con body String
      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.body.isEmpty) {
        return ResponseApi(success: false, message: 'No se pudo ejecutar la petición');
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final responseApi = ResponseApi.fromJson(body);
      // Si hay error de validación (422), extraer mensaje de photo si existe
      if (response.statusCode == 422 && body['errors'] is Map) {
        final errors = body['errors'] as Map<String, dynamic>;
        if (errors['photo'] != null) {
          final photoErrors = errors['photo'];
          final msg = photoErrors is List && photoErrors.isNotEmpty
              ? photoErrors.first.toString()
              : photoErrors.toString();
          return ResponseApi(success: false, message: 'Foto: $msg');
        }
      }
      return responseApi;
    } catch (e) {
      print('❌ Error actualizando cliente: $e');
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  Future<ResponseApi> deleteCustomer(String customerId) async {
    _initializeToken();
    try {
      print('🗑️ Eliminando cliente: $customerId');
      print('🌐 URL: $url/customers/$customerId');
      
      Response response = await delete(
        '$url/customers/$customerId',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );
      
      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.body == null) {
        return ResponseApi(
          success: false,
          message: 'No se pudo ejecutar la petición',
        );
      }

      ResponseApi responseApi = ResponseApi.fromJson(response.body);
      return responseApi;
    } catch (e) {
      print('❌ Error eliminando cliente: $e');
      return ResponseApi(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  // Buscar clientes (búsqueda rápida)
  Future<List<Customer>> searchCustomers(String query) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return [];
    }

    try {
      Response response = await get(
        '$url/customers/search?query=${Uri.encodeComponent(query)}',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        List dataList = [];
        
        if (response.body['data'] != null) {
          if (response.body['data'] is List) {
            dataList = response.body['data'];
          }
        }

        return dataList.map((e) => Customer.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error al buscar clientes: $e');
      return [];
    }
  }

  // Obtener estadísticas del cliente
  Future<Map<String, dynamic>?> getCustomerStatistics(String customerId) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return null;
    }

    try {
      Response response = await get(
        '$url/customers/$customerId/statistics',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        if (response.body['data'] != null) {
          return response.body['data'] as Map<String, dynamic>;
        }
      }
      return null;
    } catch (e) {
      print('Error al obtener estadísticas del cliente: $e');
      return null;
    }
  }

  // Búsqueda de datos fiscales por DNI
  Future<Map<String, dynamic>?> searchFiscalDataByDNI(String dni) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return null;
    }

    try {
      Response response = await get(
        '$url/dni/lookup/$dni',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        if (response.body['data'] != null) {
          return response.body['data'] as Map<String, dynamic>;
        }
        return response.body as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error al buscar datos fiscales por DNI: $e');
      return null;
    }
  }

  // Búsqueda de datos fiscales por RUC
  Future<Map<String, dynamic>?> searchFiscalDataByRUC(String ruc) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return null;
    }

    try {
      Response response = await get(
        '$url/vat/lookup/$ruc',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        if (response.body['data'] != null) {
          return response.body['data'] as Map<String, dynamic>;
        }
        return response.body as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error al buscar datos fiscales por RUC: $e');
      return null;
    }
  }

  // Obtener órdenes de un cliente específico
  Future<Map<String, dynamic>?> getCustomerOrders(String customerId, {int page = 1}) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return null;
    }

    try {
      Response response = await get(
        '$url/customers/$customerId/orders?page=$page',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        return response.body as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error al obtener órdenes del cliente: $e');
      return null;
    }
  }

  /// Busca datos de un cliente por RUC o DNI usando la API externa
  /// Detecta automáticamente el tipo según la longitud del número
  /// RUC: 11 dígitos, DNI: 8 dígitos
  Future<Map<String, dynamic>> searchCustomerByVat(String vatNumber, String identificationType) async {
    _initializeToken();
    
    print('\n');
    print('═══════════════════════════════════════════════════════════');
    print('🔍 INICIANDO BÚSQUEDA DE CLIENTE');
    print('═══════════════════════════════════════════════════════════');
    print('📋 Parámetros de búsqueda:');
    print('   • Tipo de identificación: $identificationType');
    print('   • Número ingresado: $vatNumber');
    print('   • Longitud del número: ${vatNumber.length} dígitos');
    print('   • URL base del provider: $url');
    print('   • Token disponible: ${_token != null && _token!.isNotEmpty}');
    if (_token != null && _token!.isNotEmpty) {
      print('   • Token (primeros 20 chars): ${_token!.substring(0, _token!.length > 20 ? 20 : _token!.length)}...');
    }
    print('═══════════════════════════════════════════════════════════');
    
    if (_token == null || _token!.isEmpty) {
      print('❌ ERROR: Token de autenticación no encontrado');
      throw Exception('Token de autenticación no encontrado. Por favor, inicia sesión para usar la búsqueda por API.');
    }
    
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
      
      String searchUrl;
      
      if (identificationType.toUpperCase() == 'RUC' && vatNumber.length == 11) {
        // Buscar por RUC
        searchUrl = '$url/vat/lookup/$vatNumber';
        print('🔍 Búsqueda por RUC detectada');
        print('   • Validación: RUC con 11 dígitos ✓');
      } else if (identificationType.toUpperCase() == 'DNI' && vatNumber.length == 8) {
        // Buscar por DNI
        searchUrl = '$url/dni/lookup/$vatNumber';
        print('🔍 Búsqueda por DNI detectada');
        print('   • Validación: DNI con 8 dígitos ✓');
      } else {
        print('❌ ERROR: Formato de identificación inválido');
        print('   • Tipo recibido: $identificationType');
        print('   • Longitud recibida: ${vatNumber.length}');
        print('   • Esperado RUC: 11 dígitos');
        print('   • Esperado DNI: 8 dígitos');
        throw Exception('Formato de identificación inválido: $identificationType - ${vatNumber.length} dígitos');
      }
      
      print('\n📤 PREPARANDO PETICIÓN HTTP:');
      print('   • Método: GET');
      print('   • URL completa: $searchUrl');
      print('   • Headers enviados:');
      headers.forEach((key, value) {
        if (key == 'Authorization') {
          print('     - $key: Bearer ${value.substring(7, value.length > 27 ? 27 : value.length)}...');
        } else {
          print('     - $key: $value');
        }
      });
      print('═══════════════════════════════════════════════════════════');
      
      final DateTime requestStartTime = DateTime.now();
      print('⏱️  Iniciando petición HTTP a las ${requestStartTime.toIso8601String()}');
      
      Response response = await get(
        searchUrl,
        headers: headers,
      );
      
      final DateTime requestEndTime = DateTime.now();
      final Duration requestDuration = requestEndTime.difference(requestStartTime);
      
      print('\n📥 RESPUESTA RECIBIDA:');
      print('   • Tiempo de respuesta: ${requestDuration.inMilliseconds}ms');
      print('   • Status Code: ${response.statusCode}');
      print('   • Status Text: ${response.statusText}');
      print('   • Content-Type: ${response.headers?['content-type'] ?? 'No especificado'}');
      print('   • Content-Length: ${response.headers?['content-length'] ?? 'No especificado'}');
      print('   • Tipo de body: ${response.body.runtimeType}');
      
      if (response.body != null) {
        if (response.body is Map) {
          print('   • Body (Map):');
          final bodyMap = response.body as Map<String, dynamic>;
          bodyMap.forEach((key, value) {
            if (value is String && value.length > 100) {
              print('     - $key: ${value.substring(0, 100)}... (truncado)');
            } else {
              print('     - $key: $value');
            }
          });
        } else if (response.body is String) {
          final bodyString = response.body as String;
          if (bodyString.length > 500) {
            print('   • Body (String, truncado): ${bodyString.substring(0, 500)}...');
          } else {
            print('   • Body (String): $bodyString');
          }
        } else {
          print('   • Body: ${response.body}');
        }
      } else {
        print('   • Body: null o vacío');
      }
      
      print('═══════════════════════════════════════════════════════════');
      
      if (response.statusCode == 200) {
        print('✅ ÉXITO: Respuesta 200 OK');
        
        if (response.body == null) {
          print('❌ ERROR: Respuesta vacía del servidor');
          throw Exception('Respuesta vacía del servidor');
        }
        
        // Parsear la respuesta
        Map<String, dynamic> data;
        if (response.body is Map) {
          data = response.body as Map<String, dynamic>;
          print('✅ Datos parseados correctamente');
          print('   • Keys disponibles: ${data.keys.join(", ")}');
          if (data.containsKey('success')) {
            print('   • success: ${data['success']}');
          }
          if (data.containsKey('data')) {
            print('   • data existe: ${data['data'] != null}');
            if (data['data'] is Map) {
              final dataMap = data['data'] as Map<String, dynamic>;
              print('   • data keys: ${dataMap.keys.join(", ")}');
            }
          }
        } else {
          print('❌ ERROR: Formato de respuesta no válido');
          print('   • Tipo recibido: ${response.body.runtimeType}');
          throw Exception('Formato de respuesta no válido');
        }
        
        print('═══════════════════════════════════════════════════════════');
        print('✅ BÚSQUEDA COMPLETADA EXITOSAMENTE');
        print('═══════════════════════════════════════════════════════════\n');
        return data;
      } else if (response.statusCode == 401) {
        print('❌ ERROR 401: No autorizado');
        print('   • El token puede ser inválido o haber expirado');
        print('   • Verifica que hayas iniciado sesión correctamente');
        throw Exception('No autorizado. Por favor, inicia sesión con el backend para usar la búsqueda por API.');
      } else if (response.statusCode == 404) {
        print('❌ ERROR 404: No encontrado');
        print('   • Posibles causas:');
        print('     1. El endpoint no existe en el backend');
        print('     2. El RUC/DNI no existe en la base de datos');
        print('     3. La ruta del endpoint es incorrecta');
        print('   • URL intentada: $searchUrl');
        print('   • Verifica que el backend tenga implementado:');
        if (identificationType.toUpperCase() == 'RUC') {
          print('     GET /api/v1/vat/lookup/{ruc}');
        } else {
          print('     GET /api/v1/dni/lookup/{dni}');
        }
        
        String errorMessage = 'No se encontró información para el ${identificationType.toUpperCase()} $vatNumber. ';
        errorMessage += 'Verifica que el número sea correcto o que el endpoint esté disponible en el backend.';
        errorMessage += '\n\nURL intentada: $searchUrl';
        throw Exception(errorMessage);
      } else {
        print('❌ ERROR ${response.statusCode}: Error del servidor');
        String errorMessage = 'Error al buscar datos del cliente (${response.statusCode}). ';
        if (response.body != null) {
          try {
            if (response.body is Map) {
              final errorData = response.body as Map<String, dynamic>;
              print('   • Mensaje del servidor:');
              errorData.forEach((key, value) {
                print('     - $key: $value');
                if (key == 'message') {
                  errorMessage += value.toString();
                }
              });
            }
          } catch (e) {
            print('   ⚠️ No se pudo parsear el mensaje de error: $e');
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e, stackTrace) {
      print('\n');
      print('═══════════════════════════════════════════════════════════');
      print('❌ EXCEPCIÓN CAPTURADA EN BÚSQUEDA');
      print('═══════════════════════════════════════════════════════════');
      print('❌ Tipo de error: ${e.runtimeType}');
      print('❌ Mensaje de error: $e');
      print('\n📚 Stack Trace:');
      print('$stackTrace');
      print('═══════════════════════════════════════════════════════════\n');
      rethrow;
    }
  }
}


