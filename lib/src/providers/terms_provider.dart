import 'package:get/get.dart';
import 'dart:convert';
import '../models/terms.dart';
import '../models/response_api.dart';
import 'package:get_storage/get_storage.dart';
import 'config_provider.dart';

class TermsProvider extends GetConnect {
  String get url {
    final configProvider = Get.find<ConfigProvider>();
    return configProvider.apiUrl;
  }

  Future<List<Terms>> getAll() async {
    try {
      final String? token = GetStorage().read('_token');
      print('Token obtenido: $token');

      Response response = await get(
        '$url/terms',
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');
      print('🌐 URL completa: $url/terms');

      if (response.statusCode == 200) {
        List<Terms> terms = [];
        
        // Verificar si response.body es null o no tiene 'data'
        if (response.body == null) {
          print('❌ Response body es null');
          return [];
        }
        
        // Verificar si es respuesta paginada
        if (response.body['data'] != null && response.body['data']['data'] != null) {
          // Estructura paginada: data.data
          print('📥 Estructura paginada detectada');
          print('📥 Número de términos en data.data: ${response.body['data']['data'].length}');
          
          for (var item in response.body['data']['data']) {
            print('📥 Procesando término: $item');
            terms.add(Terms.fromJson(item));
          }
        } else if (response.body['data'] != null && response.body['data'] is List) {
          // Estructura simple: data directo
          print('📥 Estructura simple detectada');
          print('📥 Número de términos en data: ${response.body['data'].length}');
          
          for (var item in response.body['data']) {
            print('📥 Procesando término: $item');
            terms.add(Terms.fromJson(item));
          }
        } else {
          print('❌ Estructura de respuesta no reconocida');
          print('📥 Estructura de respuesta: ${response.body.keys}');
          return [];
        }
        
        print('✅ Términos procesados: ${terms.length}');
        return terms;
      } else {
        print('❌ Status code no es 200: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Error en getAll: $e');
      return [];
    }
  }

  Future<ResponseApi> createTerms(Terms terms) async {
    try {
      final String? token = GetStorage().read('_token');
      if (token == null || token.toString().isEmpty) {
        return ResponseApi(success: false, message: 'Token no disponible');
      }

      print('🔄 Creando términos: ${terms.name}');
      print('📤 Datos enviados: ${terms.toJson()}');
      
      // Usar JSON directo como en updateTerms, para consistencia
      final daysValue = terms.daysToPay ?? 0;
      final createData = {
        'codigo': terms.codigo ?? '',
        'name': terms.name ?? '',
        // Enviar ambos por compatibilidad: algunos backends validan `days` y otros `days_to_pay`
        'days': daysValue,
        'days_to_pay': daysValue,
      };

      print('🔍 DEBUG - JSON data:');
      createData.forEach((key, value) {
        print('  $key: $value (type: ${value.runtimeType})');
      });

      final requestUrl = '$url/terms';
      final bodyJson = jsonEncode(createData);
      print('🌐 URL: $requestUrl');
      print('📦 Body JSON (string): $bodyJson');

      Response response = await post(
        requestUrl,
        bodyJson,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      print('❌ Error en createTerms: $e');
      return ResponseApi(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  Future<ResponseApi> updateTerms(int id, Terms terms) async {
    print('🚀 INICIO - updateTerms llamado con ID: $id');
    print('📋 Terms object recibido:');
    print('   - id: ${terms.id}');
    print('   - name: ${terms.name}');
    print('   - codigo: ${terms.codigo}');
    print('   - daysToPay: ${terms.daysToPay}');

    try {
      final String? token = GetStorage().read('_token');
      print('🔑 Token obtenido: ${token != null ? "PRESENTE (${token.length} chars)" : "NULL"}');

      if (token == null || token.toString().isEmpty) {
        print('❌ ERROR: Token no disponible');
        return ResponseApi(success: false, message: 'Token no disponible');
      }

      print('🔄 Actualizando términos: $id');
      print('📤 Datos enviados: ${terms.toJson()}');

      // Usar JSON directo como en updateByCodigo, ya que FormData con _method=PUT no funciona
      final daysValue = terms.daysToPay ?? 0;
      print('🔢 daysValue calculado: $daysValue (tipo: ${daysValue.runtimeType})');

      final updateData = {
        'codigo': terms.codigo ?? '',
        'name': terms.name ?? '',
        // Enviar ambos por compatibilidad: algunos backends validan `days` y otros `days_to_pay`
        'days': daysValue,
        'days_to_pay': daysValue,
      };

      print('🔍 DEBUG - JSON data a enviar:');
      updateData.forEach((key, value) {
        print('  $key: $value (type: ${value.runtimeType})');
      });

      final requestUrl = '$url/terms/$id';
      print('🌐 URL construida: $requestUrl');

      final headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      print('📨 Headers: $headers');

      final bodyJson = jsonEncode(updateData);
      print('📦 Body JSON (string): $bodyJson');

      print('📡 Enviando petición PUT...');
      Response response = await put(
        requestUrl,
        bodyJson,
        headers: headers,
      );

      print('📥 Respuesta recibida:');
      print('   - Status Code: ${response.statusCode}');
      print('   - Response Body: ${response.body}');
      print('   - Response Body Type: ${response.body?.runtimeType}');

      if (response.body == null) {
        print('❌ ERROR: No se recibió respuesta del servidor (body es null)');
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      print('📋 Intentando parsear respuesta como ResponseApi...');
      final result = ResponseApi.fromJson(response.body);
      print('✅ Respuesta parseada exitosamente:');
      print('   - success: ${result.success}');
      print('   - message: ${result.message}');

      print('🏁 FIN - updateTerms completado exitosamente');
      return result;

    } catch (e) {
      print('❌ ERROR en updateTerms: $e');
      print('   - Tipo de error: ${e.runtimeType}');
      print('   - Stack trace: ${StackTrace.current}');
      return ResponseApi(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  Future<ResponseApi> deleteTerms(int termsId) async {
    try {
      final String? token = GetStorage().read('_token');
      if (token == null || token.toString().isEmpty) {
        return ResponseApi(success: false, message: 'Token no disponible');
      }

      print('🗑️ Eliminando términos: $termsId');

      Response response = await delete(
        '$url/terms/$termsId',
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('🌐 URL: $url/terms/$termsId');
      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      print('❌ Error en deleteTerms: $e');
      return ResponseApi(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  // Buscar términos
  Future<List<Terms>> searchTerms(String query) async {
    try {
      final String? token = GetStorage().read('_token');
      print('Token obtenido: $token');

      Response response = await get(
        '$url/terms/search?query=${Uri.encodeComponent(query)}',
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        List dataList = [];
        
        if (response.body['data'] != null) {
          if (response.body['data'] is List) {
            dataList = response.body['data'];
          }
        }

        return dataList.map((e) => Terms.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('❌ Error en searchTerms: $e');
      return [];
    }
  }

  // Obtener términos para select
  Future<List<Terms>> getTermsForSelect() async {
    try {
      final String? token = GetStorage().read('_token');
      print('Token obtenido: $token');

      Response response = await get(
        '$url/terms/get-all-for-select',
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        List dataList = [];
        
        if (response.body['data'] != null) {
          if (response.body['data'] is List) {
            dataList = response.body['data'];
          }
        }

        return dataList.map((e) => Terms.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('❌ Error en getTermsForSelect: $e');
      return [];
    }
  }

  // Actualizar términos por código
  Future<ResponseApi> updateByCodigo(String codigo, int days) async {
    try {
      final String? token = GetStorage().read('_token');
      if (token == null || token.isEmpty) {
        return ResponseApi(success: false, message: 'Token no disponible');
      }

      final Map<String, dynamic> updateData = {
        'codigo': codigo,
        // Enviar ambos por compatibilidad con validaciones del backend
        'days': days,
        'days_to_pay': days,
      };

      final bodyJson = jsonEncode(updateData);
      print('📦 Body JSON (string): $bodyJson');

      Response response = await put(
        '$url/terms/update-by-codigo',
        bodyJson,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('🌐 URL: $url/terms/update-by-codigo');
      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        String responseBody = response.body?.toString() ?? '';
        
        // Si la respuesta es solo un string como "Tenant OK: mich-loans"
        if (responseBody.contains('Tenant OK:')) {
          return ResponseApi(
            success: true,
            message: 'Términos actualizados exitosamente',
            data: responseBody,
          );
        }
        
        // Si es JSON, intentar parsearlo
        if (response.body is Map) {
          return ResponseApi.fromJson(response.body);
        }
        
        return ResponseApi(
          success: true,
          message: responseBody.isNotEmpty ? responseBody : 'Términos actualizados exitosamente',
        );
      } else {
        return ResponseApi(
          success: false,
          message: response.body['message'] ?? 'Error al actualizar términos',
        );
      }
    } catch (e) {
      print('❌ Error en updateByCodigo: $e');
      return ResponseApi(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  Future<Terms?> getById(int id) async {
    try {
      final String? token = GetStorage().read('_token');
      if (token == null || token.toString().isEmpty) {
        print('❌ getById: Token no disponible');
        return null;
      }

      final requestUrl = '$url/terms/$id';
      print('🔎 GET terms by id: $requestUrl');

      final response = await get(
        requestUrl,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 getById Status Code: ${response.statusCode}');
      print('📥 getById Response Body: ${response.body}');

      if (response.statusCode != 200 || response.body == null) {
        return null;
      }

      final body = response.body;
      if (body is Map && body['data'] is Map) {
        return Terms.fromJson(Map<String, dynamic>.from(body['data']));
      }
      if (body is Map) {
        return Terms.fromJson(Map<String, dynamic>.from(body));
      }

      return null;
    } catch (e) {
      print('❌ Error en getById: $e');
      return null;
    }
  }
}


