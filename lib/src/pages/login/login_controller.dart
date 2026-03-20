
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../models/response_api.dart';
import '../../providers/user_provider.dart';
import '../../providers/config_provider.dart';
import '../../models/user.dart';

class LoginController extends GetxController {

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  UserProvider userProvider = UserProvider();
  RxString errorMessage = ''.obs;
  RxBool passwordObscured = true.obs;
  RxBool isLoggingIn = false.obs;

  void goToRegisterPage() {
    // Validar si el backend está en modo pruebas antes de permitir acceso al registro
    if (isBackendInTestMode()) {
      _showTestModeMessage();
      return;
    }
    
    // Si no está en modo pruebas, permitir acceso al registro
    Get.toNamed('/register');
  }

  void login() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    print('Email $email');
    print('Password $password');

    if (isValidForm(email, password)) {
      isLoggingIn.value = true;
      ResponseApi responseApi = await userProvider.login(email, password);
      print('Response API: ${responseApi.toJson()} ');

      if (responseApi.success == true) {
        errorMessage.value = '';
        // Guardar todos los datos del usuario en memoria
        GetStorage().write('user', responseApi.data);
        GetStorage().write('_email', email);
        GetStorage().write('_password', password);

        User userSession = User.fromJson(GetStorage().read('user') ?? {});

        // Guardar token y datos específicos del usuario
        GetStorage().write('_token', userSession.token);
        GetStorage().write('_user_id', userSession.id);
        GetStorage().write('_user_name', userSession.name);
        GetStorage().write('_user_lastname', userSession.lastname);
        GetStorage().write('_user_email', userSession.email);
        GetStorage().write('_user_phone', userSession.phone);
        // Guardar la mejor referencia de imagen: priorizar image_local si existe
        GetStorage().write('_user_image', userSession.imageLocal ?? userSession.image);
        GetStorage().write('_user_type', userSession.userType);
        GetStorage().write('_store_id', userSession.storeId);
        GetStorage().write('_messenger_id', userSession.messengerId);
        
        print('🔐 Datos del usuario guardados en memoria:');
        print('   - Token: ${userSession.token}');
        print('   - ID: ${userSession.id}');
        print('   - Nombre: ${userSession.name}');
        print('   - Apellido: ${userSession.lastname}');
        print('   - Email: ${userSession.email}');
        print('   - Teléfono: ${userSession.phone}');
        print('   - Tipo de usuario: ${userSession.userType}');
        print('   - Store ID: ${userSession.storeId}');

        // Navegar a la página principal
        goToHomePage();

      } else {
        final msg = responseApi.message ?? 'Usuario o contraseña incorrectos';
        errorMessage.value = msg;
        Get.snackbar(
          'Credenciales inválidas',
          msg,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );
      }
      isLoggingIn.value = false;
    }
  }

  void togglePasswordVisibility() {
    passwordObscured.value = !passwordObscured.value;
  }


  void goToHomePage() {
    Get.offNamedUntil('/home', (route) => false);
  }

  bool isValidForm(String email, String password) {
    if (email.isEmpty) {
      Get.snackbar('Formulario no valido', 'Debes ingresar el Email');
      return false;
    }

    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Formulario no valido', 'Debes ingresar el Email Valido');
      return false;
    }

    if (password.isEmpty) {
      Get.snackbar('Formulario no valido', 'Debes ingresar la Contraseña');
      return false;
    }
    return true;
  }

  // Validar si el backend está en modo pruebas
  bool isBackendInTestMode() {
    final configProvider = Get.find<ConfigProvider>();
    final backendUrl = configProvider.backendUrl.value;
    
    // Verificar si la URL del backend es EXACTAMENTE igual a modo pruebas
    return backendUrl == 'https://db.fullapps.us/';
  }

  // Mostrar mensaje de modo pruebas
  void _showTestModeMessage() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info, color: Colors.orange),
            SizedBox(width: 8),
            Text(
              'Modo Pruebas',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'En esta configuración no es posible dar de alta nuevos usuaarios, solo esta en modo pruebas para usuarios en modo general, si desea una configuración gratuita para tu empresa comunícate con nosotros...',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Información de Contacto:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.phone, size: 16, color: Colors.blue.shade600),
                      SizedBox(width: 8),
                      Text('+51 941 460 860'),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.email, size: 16, color: Colors.blue.shade600),
                      SizedBox(width: 8),
                      Text('alejandro.gandara33@gmail.com'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Cerrar el diálogo
            },
            child: Text(
              'Entendido',
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // Mostrar mensaje de ayuda con credenciales de modo pruebas
  void showHelpMessage() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.help, color: Colors.blue),
            SizedBox(width: 8),
            Text(
              'Modo Pruebas',
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Para acceder en modo pruebas, utiliza las siguientes credenciales:',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Para Administrador:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.green.shade600),
                      SizedBox(width: 8),
                      Text(
                        'Usuario: admin@gmail.com',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.lock, size: 16, color: Colors.green.shade600),
                      SizedBox(width: 8),
                      Text(
                        'Password: admin',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Para Vendedor:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade700,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.orange.shade600),
                      SizedBox(width: 8),
                      Text(
                        'Usuario: ventas1@gmail.com',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.lock, size: 16, color: Colors.orange.shade600),
                      SizedBox(width: 8),
                      Text(
                        'Password: ventas',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Cerrar el diálogo
            },
            child: Text(
              'Entendido',
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }
}
