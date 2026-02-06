import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../../models/currency.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/currency_provider.dart';

class OperationsAdminCurrenciesCreateController extends GetxController {
  final CurrencyProvider currencyProvider = CurrencyProvider();

  final TextEditingController codigoController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController signoController = TextEditingController();

  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
  }

  bool isValidForm() {
    if (codigoController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el código de la moneda');
      return false;
    }

    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el nombre de la moneda');
      return false;
    }

    if (signoController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el signo de la moneda');
      return false;
    }

    return true;
  }

  Future<void> createCurrency() async {
    if (!isValidForm()) return;

    isLoading.value = true;

    try {
      Currency newCurrency = Currency(
        codigo: codigoController.text.trim(),
        name: nameController.text.trim(),
        signo: signoController.text.trim(),
      );

      ResponseApi response = await currencyProvider.createCurrency(newCurrency);

      if (response.success == true) {
        print('✅ La Moneda fue creada exitosamente');
        Get.back(result: true);
      } else {
        Get.snackbar(
          '❌ Error al Crear',
          response.message ?? 'No se pudo crear la moneda',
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

  void clearForm() {
    codigoController.clear();
    nameController.clear();
    signoController.clear();
  }

  @override
  void onClose() {
    codigoController.dispose();
    nameController.dispose();
    signoController.dispose();
    super.onClose();
  }
}
