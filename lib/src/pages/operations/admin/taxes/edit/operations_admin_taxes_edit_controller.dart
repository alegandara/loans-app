import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/response_api.dart';
import '../../../../../models/tax.dart';
import '../../../../../providers/taxes_provider.dart';

class OperationsAdminTaxesEditController extends GetxController {
  final TaxesProvider taxesProvider = TaxesProvider();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController percentageController = TextEditingController();
  RxBool isActive = true.obs;
  RxBool isLoading = false.obs;

  Tax? tax;

  @override
  void onInit() {
    super.onInit();
    tax = Get.arguments as Tax?;
    if (tax != null) {
      loadTaxData();
    }
  }

  void loadTaxData() {
    if (tax == null) return;
    nameController.text = tax!.name ?? '';
    percentageController.text = (tax!.percentage ?? 0).toString();
    isActive.value = tax!.isActive ?? true;
  }

  bool isValidForm() {
    if (tax == null || tax!.id == null) {
      Get.snackbar('Error', 'No se encontró el impuesto a editar');
      return false;
    }

    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el nombre del impuesto');
      return false;
    }

    final raw = percentageController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(raw);
    if (value == null) {
      Get.snackbar('Error', 'El porcentaje debe ser un número válido');
      return false;
    }
    if (value < 0 || value > 100) {
      Get.snackbar('Error', 'El porcentaje debe estar entre 0 y 100');
      return false;
    }

    return true;
  }

  Future<void> updateTax() async {
    if (!isValidForm()) return;

    isLoading.value = true;
    try {
      final raw = percentageController.text.trim().replaceAll(',', '.');
      final value = double.tryParse(raw) ?? 0.0;

      final updated = Tax(
        id: tax!.id,
        name: nameController.text.trim(),
        percentage: value,
        isActive: isActive.value,
      );

      ResponseApi response = await taxesProvider.updateTax(tax!.id!, updated);
      if (response.success == true) {
        Get.back(result: true);
        return;
      }

      Get.snackbar(
        '❌ Error al Actualizar',
        response.message ?? 'No se pudieron guardar los cambios',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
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
    percentageController.dispose();
    super.onClose();
  }
}

