import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../../models/terms.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/terms_provider.dart';

class OperationsAdminTermsCreateController extends GetxController {
  final TermsProvider termsProvider = TermsProvider();

  final TextEditingController codigoController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController daysToPayController = TextEditingController();

  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
  }

  bool isValidForm() {
    if (codigoController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el código del término');
      return false;
    }

    if (codigoController.text.trim().length != 3) {
      Get.snackbar('Error', 'El código debe tener exactamente 3 caracteres');
      return false;
    }

    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el nombre del término');
      return false;
    }

    if (daysToPayController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar los días de pago');
      return false;
    }

    final days = int.tryParse(daysToPayController.text.trim());
    if (days == null || days < 0) {
      Get.snackbar('Error', 'Los días de pago deben ser un número válido');
      return false;
    }

    return true;
  }

  Future<void> createTerms() async {
    if (!isValidForm()) return;

    isLoading.value = true;

    try {
      // Asegurar que days siempre tenga un valor válido
      final daysValue = int.tryParse(daysToPayController.text.trim());
      if (daysValue == null) {
        Get.snackbar('Error', 'Los días de pago deben ser un número válido');
        isLoading.value = false;
        return;
      }

      // Asegurar que daysToPay nunca sea null
      if (daysValue < 0) {
        Get.snackbar('Error', 'Los días de pago no pueden ser negativos');
        isLoading.value = false;
        return;
      }

      Terms newTerms = Terms(
        codigo: codigoController.text.trim().toUpperCase(),
        name: nameController.text.trim(),
        daysToPay: daysValue, // daysValue ya está validado y no es null
      );

      print('🔍 DEBUG - Terms object creado:');
      print('  codigo: ${newTerms.codigo}');
      print('  name: ${newTerms.name}');
      print('  daysToPay: ${newTerms.daysToPay} (type: ${newTerms.daysToPay.runtimeType})');

      ResponseApi response = await termsProvider.createTerms(newTerms);

      if (response.success == true) {
        print('✅ El Término fue creado exitosamente');
        // Fallback: si el backend no persiste `days` al crear, forzar con update-by-codigo
        final codigo = newTerms.codigo?.trim();
        if (codigo != null && codigo.isNotEmpty) {
          print('🛠️ POST-CREATE fallback: intentando update-by-codigo para codigo=$codigo days=$daysValue');
          final fixResponse = await termsProvider.updateByCodigo(codigo, daysValue);
          print('🛠️ POST-CREATE fallback response: success=${fixResponse.success}, message=${fixResponse.message}, data=${fixResponse.data}');
        }
        Get.back(result: true);
      } else {
        Get.snackbar(
          '❌ Error al Crear',
          response.message ?? 'No se pudo crear el término',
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
    codigoController.dispose();
    nameController.dispose();
    daysToPayController.dispose();
    super.onClose();
  }
}
