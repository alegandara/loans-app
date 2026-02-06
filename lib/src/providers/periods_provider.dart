import 'package:get/get.dart';
import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../models/period.dart';
import '../models/response_api.dart';
import 'config_provider.dart';

class PeriodsProvider extends GetConnect {
  String get url {
    final configProvider = Get.find<ConfigProvider>();
    return configProvider.apiUrl;
  }

  String? _token;

  void _initializeToken() {
    _token = GetStorage().read('_token');
  }

  Future<List<Period>> getAll(Map<String, dynamic>? params) async {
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
        '$url/periods$queryString',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        List dataList = [];
        
        if (response.body['data'] != null) {
          if (response.body['data'] is Map && response.body['data']['data'] != null) {
            dataList = response.body['data']['data'];
          } else if (response.body['data'] is List) {
            dataList = response.body['data'];
          }
        }

        return dataList.map((e) => Period.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener períodos: $e');
      return [];
    }
  }

  Future<Period?> getPeriodById(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return null;
    }

    try {
      Response response = await get(
        '$url/periods/$id',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        if (response.body['data'] != null && response.body['data']['data'] != null) {
          return Period.fromJson(response.body['data']['data']);
        } else if (response.body['data'] != null) {
          return Period.fromJson(response.body['data']);
        }
      }
      return null;
    } catch (e) {
      print('Error al obtener período: $e');
      return null;
    }
  }

  Future<ResponseApi> createPeriod(Period period) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      // El backend espera solo: { name, days } (ver API.md)
      final createData = {
        'name': period.name ?? '',
        'days': period.days ?? 0,
      };

      Response response = await post(
        '$url/periods',
        jsonEncode(createData),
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

  Future<ResponseApi> updatePeriod(int id, Period period) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      // El backend espera solo: { name, days } (ver API.md)
      final updateData = {
        'name': period.name ?? '',
        'days': period.days ?? 0,
      };

      Response response = await put(
        '$url/periods/$id',
        jsonEncode(updateData),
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

  Future<ResponseApi> deletePeriod(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await delete(
        '$url/periods/$id',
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

  Future<List<Period>> getPeriodsForSelect() async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return [];
    }

    try {
      Response response = await get(
        '$url/periods/get-all-for-select',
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

        return dataList.map((e) => Period.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener períodos para select: $e');
      return [];
    }
  }
}
