import 'package:get/get.dart';
import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../models/group.dart';
import '../models/response_api.dart';
import 'config_provider.dart';

class GroupsProvider extends GetConnect {
  String get url {
    final configProvider = Get.find<ConfigProvider>();
    return configProvider.apiUrl;
  }

  String? _token;

  void _initializeToken() {
    _token = GetStorage().read('_token');
  }

  Future<List<Group>> getAll(Map<String, dynamic>? params) async {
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
        '$url/groups$queryString',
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

        return dataList.map((e) => Group.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener grupos: $e');
      return [];
    }
  }

  Future<Group?> getGroupById(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return null;
    }

    try {
      Response response = await get(
        '$url/groups/$id',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        if (response.body['data'] != null) {
          return Group.fromJson(response.body['data']);
        }
      }
      return null;
    } catch (e) {
      print('Error al obtener grupo: $e');
      return null;
    }
  }

  Future<ResponseApi> createGroup(Group group, {List<int>? customerIds}) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await post(
        '$url/groups',
        jsonEncode(group.toRequestJson(customerIds: customerIds)),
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

  Future<ResponseApi> updateGroup(int id, Group group, {List<int>? customerIds}) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await put(
        '$url/groups/$id',
        jsonEncode(group.toRequestJson(customerIds: customerIds)),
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

  Future<ResponseApi> deleteGroup(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await delete(
        '$url/groups/$id',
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

  Future<List<Group>> getActiveGroups() async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return [];
    }

    try {
      Response response = await get(
        '$url/groups/active',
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

        return dataList.map((e) => Group.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener grupos activos: $e');
      return [];
    }
  }

  Future<List<Group>> getGroupsForSelect() async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return [];
    }

    try {
      Response response = await get(
        '$url/groups/get-all-for-select',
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

        return dataList.map((e) => Group.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener grupos para select: $e');
      return [];
    }
  }
}
