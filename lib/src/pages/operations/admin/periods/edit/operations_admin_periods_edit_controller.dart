import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/period.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/periods_provider.dart';

class OperationsAdminPeriodsEditController extends GetxController {
  final PeriodsProvider periodsProvider = PeriodsProvider();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController daysController = TextEditingController();

  RxBool isLoading = false.obs;
  Period? period;

  @override
  void onInit() {
    super.onInit();
    period = Get.arguments as Period?;
    if (period != null) {
      nameController.text = period!.name ?? '';
      daysController.text = (period!.days ?? '').toString();
    }
  }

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

  Future<void> updatePeriod() async {
    if (!isValidForm()) return;
    if (period?.id == null) {
      Get.snackbar('Error', 'No se encontró el período a editar');
      return;
    }

    isLoading.value = true;
    try {
      final days = int.parse(daysController.text.trim());

      final updated = Period(
        id: period!.id,
        name: nameController.text.trim(),
        days: days,
      );

      final ResponseApi response = await periodsProvider.updatePeriod(period!.id!, updated);

      if (response.success == true) {
        Get.back(result: true);
      } else {
        Get.snackbar(
          '❌ Error al Actualizar',
          response.message ?? 'No se pudo actualizar el período',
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

