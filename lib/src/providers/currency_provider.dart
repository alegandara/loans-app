import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../models/currency.dart';
import '../models/response_api.dart';
import 'config_provider.dart';

class CurrencyProvider extends GetConnect {
  String get _baseUrl {
    final config = Get.find<ConfigProvider>();
    // backendUrl ya trae barra al final; apiUrl agrega /api/v1
    return config.backendUrl.value.endsWith('/')
        ? config.backendUrl.value.substring(0, config.backendUrl.value.length - 1)
        : config.backendUrl.value;
  }

  Future<Currency?> getDefaultCurrency() async {
    try {
      final token = GetStorage().read('_token');
      if (token == null || token.toString().isEmpty) {
        print('❌ CurrencyProvider: token no disponible');
        return null;
      }

      final url = '$_baseUrl/api/v1/currency/default/code';
      print('💱 GET default currency -> $url');

      final Response response = await get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('💱 status: ${response.statusCode}');
      print('💱 body: ${response.body}');

      if (response.statusCode != 200 || response.body == null) {
        return null;
      }

      final body = response.body is Map<String, dynamic>
          ? response.body as Map<String, dynamic>
          : json.decode(response.bodyString ?? '{}') as Map<String, dynamic>;

      if (body['success'] == true && body['data'] is Map<String, dynamic>) {
        return Currency.fromJson(body['data'] as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('❌ CurrencyProvider error: $e');
      return null;
    }
  }

  Future<List<Currency>> getAll() async {
    try {
      final token = GetStorage().read('_token');
      if (token == null || token.toString().isEmpty) {
        print('❌ CurrencyProvider: token no disponible');
        return [];
      }

      final url = '$_baseUrl/api/v1/currency/';
      print('💱 GET currencies -> $url');

      final Response response = await get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('💱 status: ${response.statusCode}');
      print('💱 body: ${response.body}');

      if (response.statusCode != 200 || response.body == null) {
        return [];
      }

      final body = response.body is Map<String, dynamic>
          ? response.body as Map<String, dynamic>
          : json.decode(response.bodyString ?? '{}') as Map<String, dynamic>;

      if (body['success'] == true && body['data'] is List) {
        final List list = body['data'] as List;
        return list
            .whereType<Map<String, dynamic>>()
            .map((e) => Currency.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      print('❌ CurrencyProvider error (getAll): $e');
      return [];
    }
  }

  // Obtener moneda por ID
  Future<Currency?> getCurrencyById(int id) async {
    try {
      final token = GetStorage().read('_token');
      if (token == null || token.toString().isEmpty) {
        return null;
      }

      final url = '$_baseUrl/api/v1/currency/$id';
      final Response response = await get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        final body = response.body is Map<String, dynamic>
            ? response.body as Map<String, dynamic>
            : json.decode(response.bodyString ?? '{}') as Map<String, dynamic>;

        if (body['data'] != null) {
          return Currency.fromJson(body['data'] as Map<String, dynamic>);
        }
      }
      return null;
    } catch (e) {
      print('❌ Error al obtener moneda: $e');
      return null;
    }
  }

  // Crear nueva moneda
  Future<ResponseApi> createCurrency(Currency currency) async {
    try {
      final token = GetStorage().read('_token');
      if (token == null || token.toString().isEmpty) {
        return ResponseApi(success: false, message: 'Token no disponible');
      }

      final url = '$_baseUrl/api/v1/currency';
      print('🔄 Creando moneda: ${currency.name}');
      print('📤 Datos enviados: ${currency.toJson()}');
      print('🌐 URL: $url');
      
      // Crear FormData como en el proyecto React
      final formData = FormData({
        'codigo': currency.codigo ?? '',
        'name': currency.name ?? '',
        'signo': currency.signo ?? '',
      });
      
      final Response response = await post(
        url,
        formData,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      print('❌ Error creando moneda: $e');
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  // Actualizar moneda
  Future<ResponseApi> updateCurrency(int id, Currency currency) async {
    try {
      final token = GetStorage().read('_token');
      if (token == null || token.toString().isEmpty) {
        return ResponseApi(success: false, message: 'Token no disponible');
      }

      final url = '$_baseUrl/api/v1/currency/$id';
      
      // Usar FormData con _method=PUT según la convención del backend
      final formData = FormData({
        'codigo': currency.codigo ?? '',
        'name': currency.name ?? '',
        'signo': currency.signo ?? '',
        '_method': 'PUT',
      });

      final Response response = await post(
        url,
        formData,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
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

  // Eliminar moneda
  Future<ResponseApi> deleteCurrency(int id) async {
    try {
      final token = GetStorage().read('_token');
      if (token == null || token.toString().isEmpty) {
        return ResponseApi(success: false, message: 'Token no disponible');
      }

      final url = '$_baseUrl/api/v1/currency/$id';
      final Response response = await delete(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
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


