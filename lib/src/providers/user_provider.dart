import 'package:get/get.dart';
import '../models/response_api.dart';
import '../models/user.dart';
import 'config_provider.dart';

class UserProvider extends GetConnect {
  String get url {
    final configProvider = Get.find<ConfigProvider>();
    return '${configProvider.apiUrl}/auth';
  }

  Future<Response> create(User user) async {
    Response response = await post('$url/register', user.toJson(),
        headers: {'Content-Type': 'application/json'});
    return response;
  }

  Future<ResponseApi> login(String email, String password) async {
    try {
      Response response = await post(
          '$url/login', {'email': email, 'password': password},
          headers: {'Content-Type': 'application/json'});

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      // Manejo explícito de credenciales inválidas / 401
      if (response.statusCode == 401) {
        return ResponseApi(success: false, message: 'Usuario o contraseña incorrectos');
      }

      // Otras respuestas no exitosas (400-499, 500)
      if (response.statusCode != 200 && response.statusCode != 201) {
        String message = 'Error ${response.statusCode} al iniciar sesión';
        try {
          if (response.body is Map && response.body['message'] != null) {
            message = response.body['message'].toString();
          }
        } catch (_) {}
        return ResponseApi(success: false, message: message, data: response.body);
      }

      ResponseApi responseApi = ResponseApi.fromJson(response.body);
      return responseApi;
    } catch (e) {
      return ResponseApi(success: false, message: 'No se pudo iniciar sesión: $e');
    }
  }

  Future<ResponseApi> update(User user, String _token) async {
      Response response = await put(
        '$url/update',
        user.toJson(),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token'
        }
    );

    print('regreso ${response.statusCode}');

    if (response.statusCode == 500) {
      Get.snackbar('Error', 'Error en  el Token de acceso');
      return ResponseApi();
    }
    if (response.statusCode == 401) {
      Get.snackbar('Error', 'No se Actualizo la Informacion. ');
      return ResponseApi();
    }

    ResponseApi responseApi = ResponseApi.fromJson(response.body);

    //Get.snackbar('mennsage', responseApi.data);
    return responseApi;
  }

  Future<ResponseApi> logout(String _token) async {
    Response response = await get(
        '$url/logout',
        headers: {
          'Content-Type':'application/json',
           'Authorization': 'Bearer $_token'
         }
     );

     if (response.body == null) {
       Get.snackbar('Error', 'No se pudo Ejecutar la Peticion');
       return ResponseApi();
    }
     ResponseApi responseApi = ResponseApi.fromJson(response.body);
    return responseApi;
  }
}
