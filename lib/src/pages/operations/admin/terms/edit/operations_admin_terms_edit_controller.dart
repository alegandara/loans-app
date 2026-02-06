import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../../models/terms.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/terms_provider.dart';

class OperationsAdminTermsEditController extends GetxController {
  final TermsProvider termsProvider = TermsProvider();

  final TextEditingController codigoController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController daysToPayController = TextEditingController();

  RxBool isLoading = false.obs;
  Terms? terms;

  @override
  void onInit() {
    super.onInit();
    terms = Get.arguments as Terms?;
    if (terms != null) {
      loadTermsData();
    }
  }

  void loadTermsData() {
    if (terms != null) {
      codigoController.text = terms!.codigo ?? '';
      nameController.text = terms!.name ?? '';
      daysToPayController.text = terms!.daysToPay != null ? terms!.daysToPay!.toString() : '0';
    }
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

  Future<void> updateTerms() async {
    print('🎯 INICIO - updateTerms() llamado en controlador');
    print('📝 Estado actual de controladores:');
    print('   - codigoController: "${codigoController.text}"');
    print('   - nameController: "${nameController.text}"');
    print('   - daysToPayController: "${daysToPayController.text}"');
    print('   - terms object: $terms');
    print('   - terms?.id: ${terms?.id}');

    if (!isValidForm()) {
      print('❌ ERROR: Validación falló');
      return;
    }

    if (terms == null || terms!.id == null) {
      print('❌ ERROR: Terms object es null o no tiene ID');
      Get.snackbar('Error', 'No se encontró el término a editar');
      return;
    }

    print('✅ Validaciones pasaron, procediendo con actualización');
    isLoading.value = true;

    try {
      // Asegurar que days siempre tenga un valor válido
      final daysValue = int.tryParse(daysToPayController.text.trim());
      print('🔢 Parsing daysToPayController.text: "${daysToPayController.text.trim()}" -> $daysValue');

      if (daysValue == null) {
        print('❌ ERROR: daysValue es null después del parse');
        Get.snackbar('Error', 'Los días de pago deben ser un número válido');
        isLoading.value = false;
        return;
      }

      // Asegurar que daysToPay nunca sea null
      if (daysValue < 0) {
        print('❌ ERROR: daysValue es negativo: $daysValue');
        Get.snackbar('Error', 'Los días de pago no pueden ser negativos');
        isLoading.value = false;
        return;
      }

      print('✅ daysValue validado: $daysValue');
      Terms updatedTerms = Terms(
        id: terms!.id,
        codigo: codigoController.text.trim().toUpperCase(),
        name: nameController.text.trim(),
        daysToPay: daysValue, // daysValue ya está validado y no es null
      );

      print('🔍 DEBUG - Terms object creado:');
      print('  id: ${updatedTerms.id}');
      print('  codigo: ${updatedTerms.codigo}');
      print('  name: ${updatedTerms.name}');
      print('  daysToPay: ${updatedTerms.daysToPay} (type: ${updatedTerms.daysToPay.runtimeType})');
      print('  toJson(): ${updatedTerms.toJson()}');

      print('📡 Llamando a termsProvider.updateTerms...');
      ResponseApi response = await termsProvider.updateTerms(terms!.id!, updatedTerms);
      print('📋 Respuesta del provider recibida:');
      print('   - success: ${response.success}');
      print('   - message: ${response.message}');
      print('   - data: ${response.data}');

      if (response.success == true) {
        print('✅ El Término fue actualizado exitosamente');

        // Verificación inmediata contra servidor para confirmar que realmente se persistió
        print('🔎 Verificando en servidor con GET /terms/${terms!.id} ...');
        final serverTerms = await termsProvider.getById(terms!.id!);
        if (serverTerms != null) {
          print('✅ Respuesta GET /terms/{id}:');
          print('   - id: ${serverTerms.id}');
          print('   - codigo: ${serverTerms.codigo}');
          print('   - name: ${serverTerms.name}');
          print('   - daysToPay: ${serverTerms.daysToPay}');

          if (serverTerms.daysToPay != daysValue) {
            print('⚠️ ALERTA: El servidor devolvió days=${serverTerms.daysToPay} pero se intentó guardar $daysValue');

            // Fallback: el backend a veces no persiste `days` en PUT /terms/{id}.
            // Intentar actualizar por código (endpoint que ya estaba funcionando).
            final codigo = updatedTerms.codigo?.trim();
            if (codigo != null && codigo.isNotEmpty) {
              print('🛠️ FALLBACK: intentando update-by-codigo para codigo=$codigo days=$daysValue');
              final fixResponse = await termsProvider.updateByCodigo(codigo, daysValue);
              print('🛠️ FALLBACK response: success=${fixResponse.success}, message=${fixResponse.message}, data=${fixResponse.data}');

              final serverTermsAfterFix = await termsProvider.getById(terms!.id!);
              print('🔎 Verificación después de fallback (GET /terms/{id}): ${serverTermsAfterFix?.toJson()}');

              if (serverTermsAfterFix != null && serverTermsAfterFix.daysToPay == daysValue) {
                print('✅ FALLBACK OK: days ahora es ${serverTermsAfterFix.daysToPay}');
              } else {
                print('❌ FALLBACK FALLÓ: el servidor sigue sin reflejar days correcto');
                Get.snackbar(
                  '⚠️ Guardado parcial',
                  'El servidor no reflejó los días (quedó: ${serverTermsAfterFix?.daysToPay ?? serverTerms.daysToPay}). Revisa API/Backend.',
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 5),
                  snackPosition: SnackPosition.TOP,
                  margin: const EdgeInsets.all(10),
                  borderRadius: 10,
                );
              }
            } else {
              print('❌ FALLBACK NO APLICABLE: codigo vacío');
              Get.snackbar(
                '⚠️ Guardado parcial',
                'El servidor no reflejó los días (quedó: ${serverTerms.daysToPay}). Revisa API/Backend.',
                backgroundColor: Colors.orange,
                colorText: Colors.white,
                duration: const Duration(seconds: 5),
                snackPosition: SnackPosition.TOP,
                margin: const EdgeInsets.all(10),
                borderRadius: 10,
              );
            }
          }
        } else {
          print('⚠️ No se pudo verificar en servidor (GET /terms/{id} retornó null)');
        }

        Get.snackbar(
          '✅ Término Actualizado',
          'Los datos del término se han guardado correctamente',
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
    daysToPayController.dispose();
    super.onClose();
  }
}
