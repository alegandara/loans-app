import 'package:get/get.dart';
import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../models/tax.dart';
import '../models/response_api.dart';
import 'config_provider.dart';

class TaxesProvider extends GetConnect {
  String get url {
    final configProvider = Get.find<ConfigProvider>();
    return configProvider.apiUrl;
  }

  String? _token;

  void _initializeToken() {
    _token = GetStorage().read('_token');
  }

  Future<List<Tax>> getAll(Map<String, dynamic>? params) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      print('❌ TaxesProvider.getAll: Token no disponible');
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

      final requestUrl = '$url/taxes$queryString';
      print('🌐 GET taxes URL: $requestUrl');
      print('🧾 GET taxes params: ${params ?? {}}');

      Response response = await get(
        requestUrl,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      print('📥 GET taxes status: ${response.statusCode}');
      print('📥 GET taxes body type: ${response.body?.runtimeType}');
      print('📥 GET taxes body: ${response.body}');

      if (response.statusCode != 200 || response.body == null) return [];

      List dataList = [];

      final body = response.body;
      if (body is List) {
        dataList = body;
      } else if (body is Map) {
        final data = body['data'];
        if (data is Map && data['data'] is List) {
          // Respuesta paginada: data.data
          dataList = data['data'];
        } else if (data is List) {
          // Respuesta simple: data = []
          dataList = data;
        } else if (data is Map && data['items'] is List) {
          // Variante: data.items
          dataList = data['items'];
        } else if (body['taxes'] is List) {
          // Variante: taxes = []
          dataList = body['taxes'];
        } else {
          print('⚠️ TaxesProvider.getAll: estructura no reconocida. keys=${body.keys.toList()}');
          return [];
        }
      } else {
        print('⚠️ TaxesProvider.getAll: body no es Map/List');
        return [];
      }

      final parsed = dataList
          .map((e) => Tax.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      print('✅ TaxesProvider.getAll: impuestos parseados=${parsed.length}');
      return parsed;
    } catch (e) {
      print('Error al obtener impuestos: $e');
      return [];
    }
  }

  Future<Tax?> getTaxById(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return null;
    }

    try {
      Response response = await get(
        '$url/taxes/$id',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        if (response.body['data'] != null) {
          return Tax.fromJson(response.body['data']);
        }
      }
      return null;
    } catch (e) {
      print('Error al obtener impuesto: $e');
      return null;
    }
  }

  Future<ResponseApi> createTax(Tax tax) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      // Enviar solo lo que el backend espera (API.md): { name, percentage, is_active }
      // Usamos JSON string para evitar diferencias de encoding.
      final bodyJson = jsonEncode(tax.toRequestJson());
      Response response = await post(
        '$url/taxes',
        bodyJson,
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

  Future<ResponseApi> updateTax(int id, Tax tax) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      // Enviar solo lo que el backend espera (API.md): { name, percentage, is_active }
      // Usamos JSON string para evitar diferencias de encoding.
      final bodyJson = jsonEncode(tax.toRequestJson());
      Response response = await put(
        '$url/taxes/$id',
        bodyJson,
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

  Future<ResponseApi> deleteTax(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await delete(
        '$url/taxes/$id',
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

  Future<List<Tax>> getActiveTaxes() async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return [];
    }

    try {
      Response response = await get(
        '$url/taxes/active',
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

        return dataList.map((e) => Tax.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener impuestos activos: $e');
      return [];
    }
  }

  Future<List<Tax>> getTaxesForSelect() async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return [];
    }

    try {
      Response response = await get(
        '$url/taxes/get-all-for-select',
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

        return dataList.map((e) => Tax.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener impuestos para select: $e');
      return [];
    }
  }
}
