import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../../models/customer.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/customers_provider.dart';
import '../../../../../providers/config_provider.dart';
import '../../../../../services/migo_api_service.dart';

class OperationsAdminCustomersCreateController extends GetxController {
  final CustomersProvider customersProvider = CustomersProvider();
  
  // Controllers para los campos del formulario
  final TextEditingController nameController = TextEditingController();
  final TextEditingController vatController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  
  // Variables observables
  RxBool isLoading = false.obs;
  RxBool isSearching = false.obs;
  RxString selectedIdentificationType = 'DNI'.obs;
  
  // Lista de tipos de identificación
  final List<String> identificationTypes = ['DNI', 'RUC', 'CE', 'PASAPORTE'];
  
  @override
  void onInit() {
    super.onInit();
  }
  
  bool isValidForm() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el nombre del cliente');
      return false;
    }
    
    if (vatController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el número de identificación');
      return false;
    }
    
    // Validar longitud según el tipo de identificación
    final String vatNumber = vatController.text.trim();
    if (selectedIdentificationType.value == 'RUC' && vatNumber.length != 11) {
      Get.snackbar('Error', 'El RUC debe tener 11 dígitos');
      return false;
    }
    
    if (selectedIdentificationType.value == 'DNI' && vatNumber.length != 8) {
      Get.snackbar('Error', 'El DNI debe tener 8 dígitos');
      return false;
    }
    
    if (phoneController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el teléfono');
      return false;
    }
    
    if (emailController.text.trim().isNotEmpty) {
      // Validar formato de email si se proporciona
      if (!GetUtils.isEmail(emailController.text.trim())) {
        Get.snackbar('Error', 'Debes ingresar un email válido');
        return false;
      }
    }
    
    return true;
  }

  /// Búsqueda de datos fiscales por RUC o DNI usando Migo API (apps).
  /// - RUC (11): POST https://api.migo.pe/api/v1/ruc  { token, ruc }
  /// - DNI (8):  POST https://api.migo.pe/api/v1/dni  { token, dni }
  Future<void> searchCustomer() async {
    final String documentNumber = vatController.text.trim();
    
    if (documentNumber.isEmpty) {
      Get.snackbar('Error', 'Debes ingresar un número de identificación');
      return;
    }
    
    // Detectar tipo por longitud
    String type = selectedIdentificationType.value;
    if (documentNumber.length == 8) {
      type = 'DNI';
      if (selectedIdentificationType.value != 'DNI') {
        selectedIdentificationType.value = 'DNI';
        update();
      }
    } else if (documentNumber.length == 11) {
      type = 'RUC';
      if (selectedIdentificationType.value != 'RUC') {
        selectedIdentificationType.value = 'RUC';
        update();
      }
    } else {
      if (type == 'RUC') {
        Get.snackbar('Error', 'El RUC debe tener 11 dígitos');
        return;
      }
      if (type == 'DNI') {
        Get.snackbar('Error', 'El DNI debe tener 8 dígitos');
        return;
      }
    }
    
    if (type != 'RUC' && type != 'DNI') {
      Get.snackbar(
        'Información',
        'La búsqueda automática solo está disponible para RUC y DNI',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    isSearching.value = true;
    
    try {
      final token = Get.find<ConfigProvider>().migoApiToken.value.trim();
      if (token.isEmpty) {
        throw Exception('No hay token de Migo configurado. Ve a Configuración y guarda el token.');
      }

      final service = MigoApiService(token: token);

      debugPrint(
        '[MigoApi] POST ${type == 'RUC' ? '/ruc' : '/dni'} '
        'document=$documentNumber',
      );

      final Map<String, dynamic> response = (type == 'RUC')
          ? await service.lookupRuc(documentNumber)
          : await service.lookupDni(documentNumber);

      if (MigoApiService.isSuccess(response)) {
        if (type == 'RUC') {
          nameController.text = MigoApiService.getRucName(response);
          addressController.text = MigoApiService.getRucAddress(response);
        } else {
          nameController.text = MigoApiService.getDniName(response);
          // Migo DNI no retorna dirección en el ejemplo; no sobreescribimos si ya hay algo.
        }
        update();
        Get.snackbar(
          'Éxito',
          'Datos del cliente obtenidos correctamente',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          'No encontrado',
          'No se encontraron datos para esta identificación',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      String msg = e.toString();
      if (msg.startsWith('Exception: ')) msg = msg.substring(11);
      if (msg.contains('401')) msg = 'No autorizado. Verifica tu token de Migo o conexión.';
      if (msg.contains('404')) msg = 'No se encontró información. Verifica el número.';
      Get.snackbar(
        'Error',
        msg,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isSearching.value = false;
    }
  }
  
  Future<void> createCustomer() async {
    if (!isValidForm()) return;
    
    isLoading.value = true;
    
    try {
      // Crear objeto Customer con los datos del formulario
      Customer newCustomer = Customer(
        name: nameController.text.trim(),
        vat: vatController.text.trim(),
        address: addressController.text.trim(),
        identificationType: selectedIdentificationType.value.toLowerCase(),
        phone: phoneController.text.trim(),
        email: emailController.text.trim().isEmpty ? null : emailController.text.trim(),
        notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
      );
      
      // Llamar al provider para crear
      ResponseApi response = await customersProvider.createCustomer(newCustomer);
      
      if (response.success == true) {
        print('✅ El Cliente fue creado exitosamente');
        
        // Regresar a la lista inmediatamente
        Get.back(result: true);
        
        // El snackbar se mostrará desde la lista cuando detecte el resultado
      } else {
        Get.snackbar(
          '❌ Error al Crear',
          response.message ?? 'No se pudo crear el cliente',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
          snackPosition: SnackPosition.TOP,
          margin: const EdgeInsets.all(10),
          borderRadius: 10,
        );
      }
    } catch (e) {
      Get.snackbar(
        '❌ Error Inesperado',
        'Ocurrió un problema al conectar con el servidor: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  @override
  void onClose() {
    nameController.dispose();
    vatController.dispose();
    addressController.dispose();
    phoneController.dispose();
    emailController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
