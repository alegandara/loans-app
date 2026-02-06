import 'package:get/get.dart';
import '../../../../../models/terms.dart';
import '../../../../../providers/terms_provider.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class OperationsAdminTermsListController extends GetxController {
  final TermsProvider termsProvider = TermsProvider();

  RxList<Terms> terms = <Terms>[].obs;
  RxList<Terms> filteredTerms = <Terms>[].obs;
  RxBool loading = false.obs;
  RxString errorMessage = ''.obs;
  final searchController = TextEditingController();
  RxString searchQuery = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    print('OperationsAdminTermsListController inicializado');
    ever(searchQuery, (_) => searchTerms(searchQuery.value));
    searchController.addListener(_onSearchChanged);
    loadTerms();
  }

  @override
  void onClose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    _debounce?.cancel();
    super.onClose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchQuery.value = searchController.text;
    });
  }

  void searchTerms(String query) {
    if (query.isEmpty) {
      filteredTerms.assignAll(terms);
    } else {
      final searchLower = query.toLowerCase();
      filteredTerms.assignAll(
        terms.where((term) {
          final name = term.name?.toLowerCase() ?? '';
          final code = term.codigo?.toLowerCase() ?? '';
          return name.contains(searchLower) || code.contains(searchLower);
        }).toList(),
      );
    }
    filteredTerms.refresh();
    update();
  }

  void clearSearch() {
    searchQuery.value = '';
    searchController.clear();
    filteredTerms.assignAll(terms);
    filteredTerms.refresh();
    update();
  }

  Future<void> loadTerms() async {
    loading.value = true;
    errorMessage.value = '';
    print('🔄 Llamando a loadTerms()');
    
    try {
      final result = await termsProvider.getAll();
      print('📊 Términos recibidos: ${result.length}');
      print('📋 Nombres de términos: ${result.map((t) => t.name).toList()}');
      
      terms.assignAll(result);
      filteredTerms.assignAll(result);
      terms.refresh();
      filteredTerms.refresh();
      update(); // Forzar reconstrucción de la UI
      
      if (result.isEmpty) {
        errorMessage.value = 'No se encontraron términos';
        print('⚠️ No se encontraron términos');
      } else {
        print('✅ Términos cargados exitosamente');
      }
      
    } catch (e) {
      print('❌ Error en loadTerms: $e');
      errorMessage.value = 'Error al cargar términos: $e';
      terms.clear();
      filteredTerms.clear();
    } finally {
      loading.value = false;
    }
  }

  Future<void> deleteTerms(int termsId) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar estos términos?'),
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
      print('🗑️ Confirmado eliminar términos: $termsId');
      loading.value = true;
      
      try {
        final response = await termsProvider.deleteTerms(termsId);
        
        if (response.success == true) {
          print('✅ Términos eliminados exitosamente');
          Get.snackbar(
            '✅ Términos Eliminados',
            'Los términos han sido eliminados correctamente',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: Duration(seconds: 3),
            snackPosition: SnackPosition.TOP,
            margin: EdgeInsets.all(10),
            borderRadius: 10,
          );
          loadTerms(); // Recargar la lista
        } else {
          print('❌ Error al eliminar términos: ${response.message}');
          Get.snackbar(
            '❌ Error al Eliminar',
            response.message ?? 'No se pudieron eliminar los términos',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: Duration(seconds: 4),
            snackPosition: SnackPosition.TOP,
            margin: EdgeInsets.all(10),
            borderRadius: 10,
          );
        }
      } catch (e) {
        print('❌ Excepción al eliminar términos: $e');
        Get.snackbar(
          '❌ Error Inesperado',
          'Ocurrió un problema al eliminar los términos: $e',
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
