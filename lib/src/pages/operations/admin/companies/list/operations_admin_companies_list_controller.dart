import 'package:get/get.dart';
import '../../../../../models/company.dart';
import '../../../../../providers/companies_provider.dart';
import 'package:flutter/material.dart';

class OperationsAdminCompaniesListController extends GetxController {
  final CompaniesProvider companiesProvider = CompaniesProvider();

  RxList<Company> companies = <Company>[].obs;
  RxBool loading = false.obs;
  RxString errorMessage = ''.obs;
  
  // Para manejar empresa única
  Company? get currentCompany => companies.isNotEmpty ? companies.first : null;
  bool get hasCompany => companies.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    print('OperationsAdminCompaniesListController inicializado');
    loadCompanies();
  }

  Future<void> loadCompanies() async {
    loading.value = true;
    errorMessage.value = '';
    print('🔄 Llamando a loadCompanies()');
    
    try {
      final result = await companiesProvider.getAll();
      print('📊 Empresas recibidas: ${result.length}');
      print('📋 Nombres de empresas: ${result.map((c) => c.name).toList()}');
      
      companies.assignAll(result);
      companies.refresh();
      
      if (result.isEmpty) {
        errorMessage.value = 'No se encontraron empresas';
        print('⚠️ No se encontraron empresas');
      } else {
        print('✅ Empresas cargadas exitosamente');
      }
      
    } catch (e) {
      print('❌ Error en loadCompanies: $e');
      errorMessage.value = 'Error al cargar empresas: $e';
      companies.clear();
    } finally {
      loading.value = false;
      update(); // Forzar reconstrucción de la UI después de cambiar loading
      print('🔄 UI actualizada después de cargar empresas');
    }
  }

  Future<void> deleteCompany(String companyId) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar esta empresa?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      print('🗑️ Confirmado eliminar empresa: $companyId');
      loading.value = true;
      
      try {
        final response = await companiesProvider.deleteCompany(companyId);
        
        if (response.success == true) {
          print('✅ Empresa eliminada exitosamente');
          Get.snackbar(
            '✅ Empresa Eliminada',
            'La empresa ha sido eliminada correctamente',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: Duration(seconds: 3),
            snackPosition: SnackPosition.TOP,
            margin: EdgeInsets.all(10),
            borderRadius: 10,
          );
          loadCompanies(); // Recargar la lista
        } else {
          print('❌ Error al eliminar empresa: ${response.message}');
          Get.snackbar(
            '❌ Error al Eliminar',
            response.message ?? 'No se pudo eliminar la empresa',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: Duration(seconds: 4),
            snackPosition: SnackPosition.TOP,
            margin: EdgeInsets.all(10),
            borderRadius: 10,
          );
        }
      } catch (e) {
        print('❌ Excepción al eliminar empresa: $e');
        Get.snackbar(
          '❌ Error Inesperado',
          'Ocurrió un problema al eliminar la empresa: $e',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: Duration(seconds: 4),
          snackPosition: SnackPosition.TOP,
          margin: EdgeInsets.all(10),
          borderRadius: 10,
        );
      } finally {
        loading.value = false;
      }
    }
  }
}
