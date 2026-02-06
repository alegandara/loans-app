import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../../models/customer.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/customers_provider.dart';
import '../../../../../providers/config_provider.dart';
import '../../../../../services/migo_api_service.dart';

class OperationsAdminCustomersEditController extends GetxController {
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
  Customer? customer;
  
  // Lista de tipos de identificación
  final List<String> identificationTypes = ['DNI', 'RUC', 'CE', 'PASAPORTE'];
  
  @override
  void onInit() {
    super.onInit();
    // Obtener el customer pasado como argumento
    customer = Get.arguments as Customer?;
    if (customer != null) {
      loadCustomerData();
    }
  }
  
  void loadCustomerData() {
    if (customer != null) {
      nameController.text = customer!.name ?? '';
      vatController.text = customer!.vat ?? '';
      addressController.text = customer!.address ?? '';
      phoneController.text = customer!.phone ?? '';
      emailController.text = customer!.email ?? '';
      notesController.text = customer!.notes ?? '';
      
      // Normalizar el tipo de identificación a mayúsculas para que coincida con los items del dropdown
      String? identificationType = customer!.identificationType;
      if (identificationType != null && identificationType.isNotEmpty) {
        // Convertir a mayúsculas y verificar que esté en la lista
        String normalizedType = identificationType.toUpperCase();
        if (identificationTypes.contains(normalizedType)) {
          selectedIdentificationType.value = normalizedType;
        } else {
          // Si no está en la lista, usar DNI por defecto
          print('⚠️ Tipo de identificación "$identificationType" no reconocido, usando DNI por defecto');
          selectedIdentificationType.value = 'DNI';
        }
      } else {
        selectedIdentificationType.value = 'DNI';
      }
    }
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

  /// Busca datos del cliente por RUC o DNI usando la API
  /// Detecta automáticamente el tipo de identificación según la longitud del número
  Future<void> searchCustomer() async {
    final String vatNumber = vatController.text.trim();
    
    if (vatNumber.isEmpty) {
      Get.snackbar('Error', 'Debes ingresar un número de identificación');
      return;
    }
    
    // Detectar automáticamente el tipo de identificación según la longitud
    // Si tiene 8 caracteres, es DNI; si tiene 11, es RUC
    if (vatNumber.length == 8) {
      // Cambiar automáticamente a DNI si el usuario ingresó 8 dígitos
      if (selectedIdentificationType.value != 'DNI') {
        selectedIdentificationType.value = 'DNI';
        print('🔄 Tipo de identificación cambiado automáticamente a DNI (8 dígitos detectados)');
        update(); // Actualizar la UI
      }
    } else if (vatNumber.length == 11) {
      // Cambiar automáticamente a RUC si el usuario ingresó 11 dígitos
      if (selectedIdentificationType.value != 'RUC') {
        selectedIdentificationType.value = 'RUC';
        print('🔄 Tipo de identificación cambiado automáticamente a RUC (11 dígitos detectados)');
        update(); // Actualizar la UI
      }
    } else {
      // Si no tiene 8 ni 11 dígitos, validar según el tipo seleccionado
      if (selectedIdentificationType.value == 'RUC' && vatNumber.length != 11) {
        Get.snackbar('Error', 'El RUC debe tener 11 dígitos');
        return;
      }
      
      if (selectedIdentificationType.value == 'DNI' && vatNumber.length != 8) {
        Get.snackbar('Error', 'El DNI debe tener 8 dígitos');
        return;
      }
    }
    
    // Solo permitir búsqueda por API para RUC y DNI
    if (selectedIdentificationType.value != 'RUC' && selectedIdentificationType.value != 'DNI') {
      Get.snackbar(
        'ℹ️ Información',
        'La búsqueda automática solo está disponible para RUC y DNI',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }
    
    isSearching.value = true;
    
    try {
      final String type = selectedIdentificationType.value;
      final token = Get.find<ConfigProvider>().migoApiToken.value.trim();
      if (token.isEmpty) {
        throw Exception('No hay token de Migo configurado. Ve a Configuración y guarda el token.');
      }

      final service = MigoApiService(token: token);

      debugPrint('[MigoApi] POST ${type == 'RUC' ? '/ruc' : '/dni'} document=$vatNumber');

      final Map<String, dynamic> response =
          (type == 'RUC') ? await service.lookupRuc(vatNumber) : await service.lookupDni(vatNumber);

      if (!MigoApiService.isSuccess(response)) {
        Get.snackbar(
          '⚠️ No encontrado',
          'No se encontraron datos para esta identificación',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      if (type == 'RUC') {
        nameController.text = MigoApiService.getRucName(response);
        addressController.text = MigoApiService.getRucAddress(response);
      } else {
        nameController.text = MigoApiService.getDniName(response);
        // Migo DNI no retorna dirección en el ejemplo; no sobreescribimos dirección.
      }

      update();

      Get.snackbar(
        '✅ Éxito',
        'Datos del cliente obtenidos correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      String errorMessage = e.toString();
      
      // Remover prefijos comunes de Exception
      if (errorMessage.startsWith('Exception: ')) {
        errorMessage = errorMessage.substring('Exception: '.length);
      }
      
      if (errorMessage.contains('401') || errorMessage.contains('No autorizado') || errorMessage.contains('Unauthenticated')) {
        errorMessage = 'No autorizado. Verifica tu token de Migo o conexión.';
      } else if (errorMessage.contains('404')) {
        errorMessage = 'No se encontró información para este ${selectedIdentificationType.value}. Verifica el número.';
      }
      
      Get.snackbar(
        '❌ Error',
        errorMessage,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
        snackPosition: SnackPosition.TOP,
        maxWidth: 400,
      );
    } finally {
      isSearching.value = false;
    }
  }
  
  Future<void> updateCustomer() async {
    if (!isValidForm()) return;
    
    if (customer == null) {
      Get.snackbar('Error', 'No se encontró el cliente a editar');
      return;
    }
    
    isLoading.value = true;
    
    try {
      // Crear objeto Customer con los datos actualizados
      // Convertir el tipo de identificación a minúsculas para el backend
      Customer updatedCustomer = Customer(
        id: customer!.id,
        name: nameController.text.trim(),
        vat: vatController.text.trim(),
        address: addressController.text.trim(),
        identificationType: selectedIdentificationType.value.toLowerCase(),
        phone: phoneController.text.trim(),
        email: emailController.text.trim().isEmpty ? null : emailController.text.trim(),
        notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
      );
      
      // Llamar al provider para actualizar
      ResponseApi response = await customersProvider.updateCustomer(updatedCustomer);
      
      if (response.success == true) {
        print('✅ El Cliente fue actualizado exitosamente');
        Get.snackbar(
          '✅ Cliente Actualizado',
          'Los datos del cliente se han guardado correctamente',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
          snackPosition: SnackPosition.TOP,
          margin: const EdgeInsets.all(10),
          borderRadius: 10,
        );
        
        // Esperar un momento para que se vea el snackbar y luego regresar
        await Future.delayed(const Duration(milliseconds: 1500));
        Get.back(result: true); // Regresar con resultado para indicar que se actualizó
      } else {
        Get.snackbar(
          '❌ Error al Actualizar',
          response.message ?? 'No se pudieron guardar los cambios del cliente',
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
