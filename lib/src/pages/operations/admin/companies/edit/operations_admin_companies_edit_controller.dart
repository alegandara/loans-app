import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../../models/company.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/companies_provider.dart';

class OperationsAdminCompaniesEditController extends GetxController {
  final CompaniesProvider companiesProvider = CompaniesProvider();

  TextEditingController nameController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController vatController = TextEditingController();
  TextEditingController apiMigoController = TextEditingController();
  TextEditingController apiAppController = TextEditingController();

  RxBool isLoading = false.obs;
  Company? company;

  @override
  void onInit() {
    super.onInit();
    company = Get.arguments as Company?;
    if (company != null) {
      nameController.text = company!.name ?? '';
      addressController.text = company!.address ?? '';
      vatController.text = company!.vat ?? '';
      apiMigoController.text = company!.apiMigo ?? '';
      apiAppController.text = company!.apiApp ?? '';
    }
  }

  bool isValidForm() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el nombre de la empresa');
      return false;
    }
    if (addressController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar la dirección de la empresa');
      return false;
    }
    if (vatController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el número de identificación fiscal');
      return false;
    }
    return true;
  }

  Future<void> updateCompany() async {
    if (!isValidForm()) return;
    if (company == null) {
      Get.snackbar('Error', 'No se encontró la empresa a editar');
      return;
    }
    isLoading.value = true;
    try {
      Company updatedCompany = Company(
        id: company!.id,
        name: nameController.text.trim(),
        address: addressController.text.trim(),
        vat: vatController.text.trim(),
        apiMigo: apiMigoController.text.trim().isEmpty ? null : apiMigoController.text.trim(),
        apiApp: apiAppController.text.trim().isEmpty ? null : apiAppController.text.trim(),
        generaFolioSunat: company!.generaFolioSunat,
      );
      
      ResponseApi response = await companiesProvider.updateCompany(updatedCompany);
      if (response.success == true) {
        Get.snackbar(
          '✅ Empresa Actualizada',
          'Los datos de la empresa se han guardado correctamente',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
          snackPosition: SnackPosition.TOP,
          margin: const EdgeInsets.all(10),
          borderRadius: 10,
        );
        await Future.delayed(const Duration(milliseconds: 1500));
        Get.back(result: true); // Pasar resultado para indicar que se actualizó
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
    nameController.dispose();
    addressController.dispose();
    vatController.dispose();
    apiMigoController.dispose();
    apiAppController.dispose();
    super.onClose();
  }
}
