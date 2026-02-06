import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/tax.dart';
import '../../../../../providers/taxes_provider.dart';

class OperationsAdminTaxesListController extends GetxController {
  final TaxesProvider taxesProvider = TaxesProvider();

  RxList<Tax> taxes = <Tax>[].obs;
  RxList<Tax> filteredTaxes = <Tax>[].obs;
  RxBool loading = false.obs;
  RxString errorMessage = ''.obs;

  final searchController = TextEditingController();
  RxString searchQuery = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onSearchChanged);
    ever(searchQuery, (_) => searchTaxes(searchQuery.value));
    loadTaxes();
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
    _debounce = Timer(const Duration(milliseconds: 450), () {
      searchQuery.value = searchController.text;
    });
  }

  void searchTaxes(String query) {
    if (query.trim().isEmpty) {
      filteredTaxes.assignAll(taxes);
      filteredTaxes.refresh();
      update();
      return;
    }

    final q = query.toLowerCase().trim();
    filteredTaxes.assignAll(
      taxes.where((t) {
        final name = t.name?.toLowerCase() ?? '';
        final percent = (t.percentage ?? 0).toString();
        return name.contains(q) || percent.contains(q);
      }).toList(),
    );
    filteredTaxes.refresh();
    update();
  }

  void clearSearch() {
    searchQuery.value = '';
    searchController.clear();
    filteredTaxes.assignAll(taxes);
    filteredTaxes.refresh();
    update();
  }

  Future<void> loadTaxes() async {
    loading.value = true;
    errorMessage.value = '';

    try {
      // API.md: GET /taxes soporta paginación. Pedimos un per_page alto para no "perder" registros.
      var result = await taxesProvider.getAll({
        'per_page': 200,
        'sort_by': 'name',
        'sort_order': 'asc',
      });

      // Si el backend por defecto filtra activos (a veces pasa), intentar inactivos como fallback.
      if (result.isEmpty) {
        final inactive = await taxesProvider.getAll({
          'per_page': 200,
          'sort_by': 'name',
          'sort_order': 'asc',
          'is_active': false,
        });
        if (inactive.isNotEmpty) {
          result = inactive;
        }
      }

      taxes.assignAll(result);
      filteredTaxes.assignAll(result);
      taxes.refresh();
      filteredTaxes.refresh();
      update();

      if (result.isEmpty) {
        errorMessage.value = 'No se encontraron impuestos';
      }
    } catch (e) {
      errorMessage.value = 'Error al cargar impuestos: $e';
      taxes.clear();
      filteredTaxes.clear();
    } finally {
      loading.value = false;
    }
  }

  Future<void> deleteTax(int id) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar este impuesto?'),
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

    if (confirmed != true) return;

    loading.value = true;
    try {
      final response = await taxesProvider.deleteTax(id);
      if (response.success == true) {
        Get.snackbar(
          '✅ Impuesto eliminado',
          'El impuesto se eliminó correctamente',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
          snackPosition: SnackPosition.TOP,
          margin: const EdgeInsets.all(10),
          borderRadius: 10,
        );
        await loadTaxes();
      } else {
        Get.snackbar(
          '❌ Error al eliminar',
          response.message ?? 'No se pudo eliminar el impuesto',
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
        '❌ Error inesperado',
        'Ocurrió un problema al eliminar: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
    } finally {
      loading.value = false;
    }
  }
}

