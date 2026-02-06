import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../../models/currency.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/currency_provider.dart';

class OperationsAdminCurrenciesEditController extends GetxController {
  final CurrencyProvider currencyProvider = CurrencyProvider();

  final TextEditingController codigoController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController signoController = TextEditingController();

  RxBool isLoading = false.obs;
  Currency? currency;

  @override
  void onInit() {
    super.onInit();
    currency = Get.arguments as Currency?;
    if (currency != null) {
      loadCurrencyData();
    }
  }

  void loadCurrencyData() {
    if (currency != null) {
      codigoController.text = currency!.codigo ?? '';
      nameController.text = currency!.name ?? '';
      signoController.text = currency!.signo ?? '';
    }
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

  Future<void> updateCurrency() async {
    if (!isValidForm()) return;

    if (currency == null || currency!.id == null) {
      Get.snackbar('Error', 'No se encontró la moneda a editar');
      return;
    }

    isLoading.value = true;

    try {
      Currency updatedCurrency = Currency(
        id: currency!.id,
        codigo: codigoController.text.trim(),
        name: nameController.text.trim(),
        signo: signoController.text.trim(),
      );

      ResponseApi response = await currencyProvider.updateCurrency(currency!.id!, updatedCurrency);

      if (response.success == true) {
        print('✅ La Moneda fue actualizada exitosamente');
        Get.snackbar(
          '✅ Moneda Actualizada',
          'Los datos de la moneda se han guardado correctamente',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
          snackPosition: SnackPosition.TOP,
          margin: const EdgeInsets.all(10),
          borderRadius: 10,
        );

        await Future.delayed(const Duration(milliseconds: 1500));
        Get.back(result: true);
      } else {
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
    signoController.dispose();
    super.onClose();
  }
}
