import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/period.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/periods_provider.dart';

class OperationsAdminPeriodsCreateController extends GetxController {
  final PeriodsProvider periodsProvider = PeriodsProvider();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController daysController = TextEditingController();

  RxBool isLoading = false.obs;

  bool isValidForm() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el nombre del período');
      return false;
    }

    final days = int.tryParse(daysController.text.trim());
    if (days == null || days < 1) {
      Get.snackbar('Error', 'Los días deben ser un número válido (mínimo 1)');
      return false;
    }

    return true;
  }

  Future<void> createPeriod() async {
    if (!isValidForm()) return;

    isLoading.value = true;
    try {
      final days = int.parse(daysController.text.trim());

      final period = Period(
        name: nameController.text.trim(),
        days: days,
      );

      final ResponseApi response = await periodsProvider.createPeriod(period);

      if (response.success == true) {
        Get.back(result: true);
      } else {
        Get.snackbar(
          '❌ Error al Crear',
          response.message ?? 'No se pudo crear el período',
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
    daysController.dispose();
    super.onClose();
  }
}

