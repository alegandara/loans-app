import 'package:get/get.dart';
import '../models/company.dart';
import '../models/response_api.dart';
import 'config_provider.dart';
import 'package:get_storage/get_storage.dart';

class CompaniesProvider extends GetConnect {
  String get url => Get.find<ConfigProvider>().apiUrl; // URL dinámica
  String? _token;

  void _initializeToken() {
    _token = GetStorage().read('_token'); // Cambiado de 'token' a '_token'
    print('Token obtenido: $_token');
  }

  Future<List<Company>> getAll() async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      print('ERROR: Token no encontrado');
      return [];
    }
    
    try {
      print('Haciendo petición GET a: $url/companies');
      print('Headers: Authorization: Bearer $_token');
      
      Response response = await get(
        '$url/companies',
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
        } else if (response.body['companies'] != null) {
          dataList = response.body['companies'];
          print('Companies encontrada: ${dataList.length} elementos');
        } else {
          print('ERROR: No se encontró data ni companies en la respuesta');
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
      
      List<Company> companies = dataList.map((e) {
        print('Procesando empresa: $e');
        return Company.fromJson(e);
      }).toList();
      
      print('Empresas procesadas: ${companies.length}');
      return companies;
      
    } catch (e) {
      print('Error al obtener empresas: $e');
      print('Stack trace: ${StackTrace.current}');
      return [];
    }
  }

  Future<ResponseApi> createCompany(Company company) async {
    _initializeToken();
    try {
      print('🔄 Creando empresa: ${company.name}');
      print('📤 Datos enviados: ${company.toJson()}');
      print('🌐 URL: $url/companies/create');
      
      // Crear el body como JSON
      Map<String, dynamic> jsonData = {
        'name': company.name ?? '',
        'address': company.address ?? '',
        'vat': company.vat ?? '',
        'api_migo': company.apiMigo ?? '',
        'api_app': company.apiApp ?? '',
      };
      
      print('🔍 DEBUG - JSON que se enviará:');
      jsonData.forEach((key, value) {
        print('  $key: "$value" (length: ${value.toString().length})');
      });
      
      print('🔍 DEBUG - Headers que se enviarán:');
      print('  Content-Type: application/json');
      print('  Accept: application/json');
      print('  Authorization: Bearer $_token');
      
      Response response = await post(
        '$url/companies/create',
        jsonData,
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
      print('❌ Error creando empresa: $e');
      return ResponseApi(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  Future<ResponseApi> updateCompany(Company company) async {
    _initializeToken();
    try {
      print('🔄 Actualizando empresa: ${company.id}');
      print('📤 Datos enviados: ${company.toJson()}');
      print('🌐 URL: $url/companies/update/${company.id}');
      
      // Crear FormData como en el proyecto React
      final formData = FormData({
        'name': company.name ?? '',
        'address': company.address ?? '',
        'vat': company.vat ?? '',
        'api_migo': company.apiMigo ?? '',
        'api_app': company.apiApp ?? '',
        '_method': 'PUT',
      });
      
      print('🔍 DEBUG - FormData creado:');
      formData.fields.forEach((field) {
        print('  ${field.key}: ${field.value}');
      });
      
      Response response = await post(
        '$url/companies/update/${company.id}',
        formData,
        headers: {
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
      print('❌ Error actualizando empresa: $e');
      return ResponseApi(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  Future<ResponseApi> deleteCompany(String companyId) async {
    _initializeToken();
    try {
      print('🗑️ Eliminando empresa: $companyId');
      print('🌐 URL: $url/companies/delete/$companyId');
      
      Response response = await delete(
        '$url/companies/delete/$companyId',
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
      print('❌ Error eliminando empresa: $e');
      return ResponseApi(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Obtiene la empresa actual (primera empresa disponible)
  Future<Company?> getCurrentCompany() async {
    try {
      final companies = await getAll();
      if (companies.isNotEmpty) {
        return companies.first;
      }
      return null;
    } catch (e) {
      print('Error al obtener empresa actual: $e');
      return null;
    }
  }
}


