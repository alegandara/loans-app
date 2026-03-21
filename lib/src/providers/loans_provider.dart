import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/loan.dart';
import '../models/loan_detail.dart';
import '../models/response_api.dart';
import 'config_provider.dart';

class LoansProvider extends GetConnect {
  String get url {
    final configProvider = Get.find<ConfigProvider>();
    return configProvider.apiUrl;
  }

  String get _storageBaseUrl {
    final configProvider = Get.find<ConfigProvider>();
    return configProvider.storageBaseUrl;
  }

  void _ensureImagePayUrl(LoanDetail d) {
    final base = _storageBaseUrl;
    if (base.isEmpty) return;
    final current = d.imagePayUrl ?? '';
    if (current.startsWith('http://') || current.startsWith('https://')) return;
    final path = (d.imagePay ?? current);
    if (path.isEmpty) return;
    final p = path.startsWith('/') ? path.substring(1) : path;
    d.imagePayUrl = p.startsWith('storage/') ? '$base/$p' : '$base/storage/$p';
  }

  String? _token;

  void _initializeToken() {
    _token = GetStorage().read('_token');
  }

  /// Obtiene los préstamos asignados a un mensajero (cobrador).
  /// GET /api/v1/loans/by-messenger/{messengerId}
  ///
  /// Concatena **todas** las páginas (`per_page` máx. 100). Usa `last_page`/`current_page`
  /// cuando existen; no confiar solo en `total` (a veces viene mal y cortaba el listado).
  Future<({List<Loan> loans, int total})> getByMessengerId(
    String messengerId, {
    Map<String, dynamic>? params,
  }) async {
    _initializeToken();
    if (_token == null || _token!.isEmpty) {
      return (loans: <Loan>[], total: 0);
    }
    try {
      final baseQuery = <String, String>{};
      if (params != null && params.isNotEmpty) {
        params.forEach((key, value) {
          final k = key.toString();
          if (k == 'page' || k == 'per_page') return;
          if (value != null && value.toString().isNotEmpty) {
            baseQuery[k] = value.toString();
          }
        });
      }

      const perPage = 100;
      final allLoans = <Loan>[];
      int totalFromApi = 0;
      int page = 1;

      while (true) {
        final queryParams = Map<String, String>.from(baseQuery);
        queryParams['page'] = '$page';
        queryParams['per_page'] = '$perPage';
        final queryString = '?${Uri(queryParameters: queryParams).query}';

        final Response response = await get(
          '$url/loans/by-messenger/$messengerId$queryString',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $_token',
          },
        );

        if (response.statusCode == 404) {
          if (page == 1) return (loans: <Loan>[], total: 0);
          break;
        }
        if (response.statusCode != 200 || response.body == null) {
          if (page == 1) return (loans: <Loan>[], total: 0);
          break;
        }

        final body = response.body is Map ? response.body as Map<String, dynamic> : null;
        if (body == null || body['data'] == null) {
          if (page == 1) return (loans: <Loan>[], total: 0);
          break;
        }

        final data = body['data'] as Map<String, dynamic>?;
        if (data == null) {
          if (page == 1) return (loans: <Loan>[], total: 0);
          break;
        }

        final loansData = data['loans'];
        if (loansData == null) {
          if (page == 1) return (loans: <Loan>[], total: 0);
          break;
        }

        List dataList;
        int? lastPage;
        int currentPage = page;

        if (loansData is Map) {
          final pag = loansData as Map<String, dynamic>;
          dataList = pag['data'] is List ? pag['data'] as List : [];
          totalFromApi = (pag['total'] is num) ? (pag['total'] as num).toInt() : dataList.length;
          if (pag['last_page'] is num) {
            lastPage = (pag['last_page'] as num).toInt();
          }
          if (pag['current_page'] is num) {
            currentPage = (pag['current_page'] as num).toInt();
          }
        } else if (loansData is List) {
          dataList = loansData;
          totalFromApi = dataList.length;
        } else {
          if (page == 1) return (loans: <Loan>[], total: 0);
          break;
        }

        final batch = dataList
            .map((e) => Loan.fromJson(e is Map ? e as Map<String, dynamic> : {}))
            .toList();

        if (page > 1 && batch.isNotEmpty) {
          final seen = allLoans.map((l) => l.id).whereType<int>().toSet();
          if (batch.every((l) => l.id != null && seen.contains(l.id!))) {
            break;
          }
        }

        allLoans.addAll(batch);

        if (loansData is! Map) break;

        if (batch.isEmpty) break;
        if (lastPage != null && currentPage >= lastPage) break;
        if (batch.length < perPage) break;
        if (lastPage == null && totalFromApi > 0 && allLoans.length >= totalFromApi) break;

        page++;
        if (page > 500) break;
      }

      return (
        loans: allLoans,
        total: totalFromApi > 0 ? totalFromApi : allLoans.length,
      );
    } catch (e) {
      print('Error getByMessengerId: $e');
      return (loans: <Loan>[], total: 0);
    }
  }

  // Get all loans with filters and pagination
  Future<List<Loan>> getAll(Map<String, dynamic>? params) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return [];
    }

    try {
      String queryString = '';
      if (params != null && params.isNotEmpty) {
        final queryParams = <String, String>{};
        params.forEach((key, value) {
          if (value != null && value.toString().isNotEmpty) {
            queryParams[key] = value.toString();
          }
        });
        if (queryParams.isNotEmpty) {
          queryString = '?${Uri(queryParameters: queryParams).query}';
        }
      }

      Response response = await get(
        '$url/loans$queryString',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        List dataList = [];
        
        if (response.body is Map) {
          // Verificar si tiene la estructura de paginación
          if (response.body['data'] != null && response.body['data'] is Map) {
            Map<String, dynamic> paginationData = response.body['data'];
            if (paginationData['data'] != null) {
              dataList = paginationData['data'];
            }
          } else if (response.body['data'] != null && response.body['data'] is List) {
            // Estructura simple sin paginación
            dataList = response.body['data'];
          } else if (response.body['loans'] != null) {
            dataList = response.body['loans'];
          }
        } else if (response.body is List) {
          dataList = response.body;
        }

        return dataList.map((e) => Loan.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener préstamos: $e');
      return [];
    }
  }

  // Get single loan by ID
  Future<Loan?> getLoanById(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return null;
    }

    try {
      Response response = await get(
        '$url/loans/$id',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        if (response.body['data'] != null) {
          return Loan.fromJson(response.body['data']);
        }
      }
      return null;
    } catch (e) {
      print('Error al obtener préstamo: $e');
      return null;
    }
  }

  // Create new loan
  Future<ResponseApi> createLoan(Loan loan) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await post(
        '$url/loans',
        jsonEncode(loan.toRequestJson()),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  // Update loan
  Future<ResponseApi> updateLoan(int id, Loan loan) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await put(
        '$url/loans/$id',
        jsonEncode(loan.toRequestJson()),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  /// Update parcial del préstamo (status, payments/balance, etc.)
  Future<ResponseApi> updateLoanFields(int id, Map<String, dynamic> fields) async {
    _initializeToken();

    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await put(
        '$url/loans/$id',
        jsonEncode(fields),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  // Delete loan
  Future<ResponseApi> deleteLoan(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await delete(
        '$url/loans/$id',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  // Get loans statistics
  Future<Map<String, dynamic>?> getLoansStatistics(Map<String, dynamic>? params) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return null;
    }

    try {
      String queryString = '';
      if (params != null && params.isNotEmpty) {
        final queryParams = <String, String>{};
        params.forEach((key, value) {
          if (value != null && value.toString().isNotEmpty) {
            queryParams[key] = value.toString();
          }
        });
        if (queryParams.isNotEmpty) {
          queryString = '?${Uri(queryParameters: queryParams).query}';
        }
      }

      Response response = await get(
        '$url/loans/statistics$queryString',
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
      print('Error al obtener estadísticas: $e');
      return null;
    }
  }

  // Loan Details methods
  Future<List<LoanDetail>> getLoanDetailsByLoan(int loanId) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return [];
    }

    try {
      Response response = await get(
        '$url/loans-details/by-loan/$loanId',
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

        final list = dataList.map((e) {
          final d = LoanDetail.fromJson(e);
          _ensureImagePayUrl(d);
          return d;
        }).toList();
        return list;
      }
      return [];
    } catch (e) {
      print('Error al obtener detalles del préstamo: $e');
      return [];
    }
  }

  Future<ResponseApi> createLoanDetail(LoanDetail detail) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await post(
        '$url/loans-details',
        jsonEncode(detail.toRequestJson()),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  Future<ResponseApi> updateLoanDetail(int id, LoanDetail detail, {File? imagePayFile}) async {
    _initializeToken();
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      if (imagePayFile != null) {
        final bytes = await imagePayFile.readAsBytes();
        if (bytes.isEmpty) {
          return ResponseApi(success: false, message: 'No se pudo leer la imagen');
        }
        final ext = imagePayFile.path.split('.').last.toLowerCase();
        if (!['jpg', 'jpeg', 'png', 'webp'].contains(ext)) {
          return ResponseApi(success: false, message: 'La imagen debe ser jpg, jpeg, png o webp');
        }
        final contentType = MediaType('image', ext == 'jpg' ? 'jpeg' : ext);
        var request = http.MultipartRequest('POST', Uri.parse('$url/loans-details/$id'));
        request.headers['Authorization'] = 'Bearer $_token';
        request.headers['Accept'] = 'application/json';
        request.fields['_method'] = 'PUT';
        request.fields['real_pay'] = (detail.realPay ?? 0).toString();
        request.fields['real_pay_day'] = detail.realPayDay ?? '';
        request.fields['days_late'] = (detail.daysLate ?? 0).toString();
        request.fields['amount_to_pay'] = (detail.amountToPay ?? 0).toString();
        request.fields['status'] = detail.status ?? 'pending';
        if (detail.grossPayment != null) request.fields['gross_payment'] = detail.grossPayment!.toString();
        request.files.add(http.MultipartFile.fromBytes(
          'image_pay',
          bytes,
          filename: 'image_pay.$ext',
          contentType: contentType,
        ));
        var streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);
        if (response.body.isEmpty) {
          return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
        }
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return ResponseApi.fromJson(body);
      }

      Response response = await put(
        '$url/loans-details/$id',
        jsonEncode(detail.toRequestJson()),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }
      final body = response.body is Map
          ? Map<String, dynamic>.from(response.body as Map)
          : jsonDecode(response.body.toString()) as Map<String, dynamic>;
      return ResponseApi.fromJson(body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  Future<ResponseApi> revertLoanDetailPayment(int id, {bool hasImage = false}) async {
    _initializeToken();
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      if (hasImage) {
        var request = http.MultipartRequest('POST', Uri.parse('$url/loans-details/$id'));
        request.headers['Authorization'] = 'Bearer $_token';
        request.headers['Accept'] = 'application/json';
        request.fields['_method'] = 'PUT';
        request.fields['real_pay'] = '0';
        request.fields['real_pay_day'] = '';
        request.fields['days_late'] = '0';
        request.fields['delete_image_pay'] = '1';
        request.fields['status'] = '';
        var streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);
        if (response.body.isEmpty) {
          return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
        }
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return ResponseApi.fromJson(body);
      }

      Response response = await put(
        '$url/loans-details/$id',
        jsonEncode({
          'real_pay': 0,
          'real_pay_day': null,
          'days_late': 0,
          'status': null,
        }),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }
      final body = response.body is Map
          ? Map<String, dynamic>.from(response.body as Map)
          : jsonDecode(response.body.toString()) as Map<String, dynamic>;
      return ResponseApi.fromJson(body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  Future<ResponseApi> deleteLoanDetail(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await delete(
        '$url/loans-details/$id',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }
}
