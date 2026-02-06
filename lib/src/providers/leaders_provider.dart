import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../models/leader_select_option.dart';
import 'config_provider.dart';

class LeadersProvider extends GetConnect {
  String get url {
    final configProvider = Get.find<ConfigProvider>();
    return configProvider.apiUrl;
  }

  String? _token;

  void _initializeToken() {
    _token = GetStorage().read('_token');
  }

  Future<List<LeaderSelectOption>> getLeadersForSelect() async {
    _initializeToken();

    if (_token == null || _token!.isEmpty) {
      return [];
    }

    try {
      Response response = await get(
        '$url/leaders/get-all-for-select',
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode != 200 || response.body == null) return [];

      final body = response.body;
      if (body is Map && body['data'] is List) {
        final list = body['data'] as List;
        return list
            .whereType<Map>()
            .map((e) => LeaderSelectOption.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      return [];
    } catch (e) {
      print('Error al obtener líderes para select: $e');
      return [];
    }
  }
}

