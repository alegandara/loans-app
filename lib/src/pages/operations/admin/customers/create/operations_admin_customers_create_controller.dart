import 'dart:io';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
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
  RxBool isGettingLocation = false.obs;
  RxnDouble latitude = RxnDouble();
  RxnDouble longitude = RxnDouble();
  RxString selectedIdentificationType = 'DNI'.obs;
  Rxn<File> photoFile = Rxn<File>();
  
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
      Get.snackbar('Error', 'Debes ingresar el número de identificación (DNI/RUC)');
      return false;
    }
    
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
    
    if (addressController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar la dirección');
      return false;
    }
    
    if (photoFile.value == null) {
      Get.snackbar('Error', 'Debes subir una foto del cliente');
      return false;
    }
    
    if (emailController.text.trim().isNotEmpty) {
      if (!GetUtils.isEmail(emailController.text.trim())) {
        Get.snackbar('Error', 'Debes ingresar un email válido');
        return false;
      }
    }
    
    return true;
  }

  Future<void> pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (image != null) {
        photoFile.value = File(image.path);
        update();
        Get.snackbar('Foto seleccionada', 'Imagen lista para subir', backgroundColor: Colors.green, colorText: Colors.white, duration: const Duration(seconds: 2));
      }
    } catch (e) {
      Get.snackbar('Error', 'No se pudo seleccionar la imagen: $e', backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  void clearPhoto() {
    photoFile.value = null;
    update();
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

  /// Obtener ubicación GPS actual del dispositivo
  Future<void> getCurrentLocation() async {
    if (addressController.text.trim().isNotEmpty) {
      final confirm = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Reemplazar dirección'),
          content: const Text(
            'Ya existe una dirección ingresada. ¿Desea reemplazarla por la que obtiene el GPS?',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Sí, reemplazar'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }
    isGettingLocation.value = true;
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          'Permiso denegado',
          'Activa la ubicación en Configuración del dispositivo',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }
      if (permission == LocationPermission.denied) {
        Get.snackbar(
          'Permiso requerido',
          'Se necesita permiso de ubicación para obtener las coordenadas',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      latitude.value = position.latitude;
      longitude.value = position.longitude;
      try {
        final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final parts = [
            p.street,
            p.subLocality,
            p.locality,
            p.administrativeArea,
            p.country,
          ].where((s) => s != null && s.isNotEmpty).toList();
          addressController.text = parts.join(', ');
        } else {
          addressController.text = '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
        }
      } catch (_) {
        addressController.text = '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
      }
      update();
      Get.snackbar(
        'Ubicación obtenida',
        'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'No se pudo obtener la ubicación: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isGettingLocation.value = false;
    }
  }

  /// Abre la aplicación de mapas (Google Maps) con la ubicación actual.
  Future<void> openLocationInMaps() async {
    final lat = latitude.value;
    final lng = longitude.value;
    if (lat == null || lng == null) return;
    // geo:0,0?q= funciona en Android; https en iOS/navegador
    final urls = [
      Uri.parse('geo:0,0?q=$lat,$lng'),
      Uri.parse('https://www.google.com/maps?q=$lat,$lng'),
    ];
    for (final url in urls) {
      try {
        if (await launchUrl(url, mode: LaunchMode.externalApplication)) {
          return;
        }
      } catch (_) {
        continue;
      }
    }
    Get.snackbar(
      'Error',
      'No se pudo abrir la aplicación de mapas',
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
  }

  bool get hasLocation => latitude.value != null && longitude.value != null;

  Future<void> createCustomer() async {
    if (!isValidForm()) return;
    
    isLoading.value = true;
    
    try {
      // Obtener messenger_id del cobrador logueado
      final messengerIdStr = GetStorage().read('_messenger_id')?.toString();
      final messengerId = messengerIdStr != null && messengerIdStr.isNotEmpty
          ? int.tryParse(messengerIdStr)
          : null;

      // Crear objeto Customer con los datos del formulario
      Customer newCustomer = Customer(
        name: nameController.text.trim(),
        vat: vatController.text.trim(),
        address: addressController.text.trim().isEmpty ? null : addressController.text.trim(),
        latitude: latitude.value,
        longitude: longitude.value,
        identificationType: selectedIdentificationType.value.toLowerCase(),
        phone: phoneController.text.trim(),
        email: emailController.text.trim().isEmpty ? null : emailController.text.trim(),
        notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
        messengerId: messengerId,
      );
      
      ResponseApi response = await customersProvider.createCustomer(newCustomer, photoFile: photoFile.value);
      
      if (response.success == true) {
        print('✅ El Cliente fue creado exitosamente');
        // Regresar al panel admin (contiene la lista de clientes en un tab)
        Get.back(result: true);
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
