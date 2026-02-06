import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/period.dart';
import '../../../../../providers/periods_provider.dart';

class OperationsAdminPeriodsListController extends GetxController {
  final PeriodsProvider periodsProvider = PeriodsProvider();

  RxList<Period> periods = <Period>[].obs;
  RxList<Period> filteredPeriods = <Period>[].obs;
  RxBool loading = false.obs;
  RxString errorMessage = ''.obs;
  final searchController = TextEditingController();
  RxString searchQuery = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    print('OperationsAdminPeriodsListController inicializado');
    ever(searchQuery, (_) => searchPeriods(searchQuery.value));
    searchController.addListener(_onSearchChanged);
    loadPeriods();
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

  void searchPeriods(String query) {
    if (query.isEmpty) {
      filteredPeriods.assignAll(periods);
    } else {
      final searchLower = query.toLowerCase();
      filteredPeriods.assignAll(
        periods.where((period) {
          final name = period.name?.toLowerCase() ?? '';
          final days = (period.days ?? 0).toString();
          return name.contains(searchLower) || days.contains(searchLower);
        }).toList(),
      );
    }
    filteredPeriods.refresh();
    update();
  }

  void clearSearch() {
    searchQuery.value = '';
    searchController.clear();
    filteredPeriods.assignAll(periods);
    filteredPeriods.refresh();
    update();
  }

  Future<void> loadPeriods() async {
    loading.value = true;
    errorMessage.value = '';
    print('🔄 Llamando a loadPeriods()');

    try {
      // Por defecto el endpoint es paginado (per_page = 15). Pedimos más para no “perder” datos.
      final result = await periodsProvider.getAll({
        'per_page': 200,
        'sort_by': 'days',
        'sort_order': 'asc',
      });

      print('📊 Períodos recibidos: ${result.length}');

      periods.assignAll(result);
      filteredPeriods.assignAll(result);
      periods.refresh();
      filteredPeriods.refresh();
      update();

      if (result.isEmpty) {
        errorMessage.value = 'No se encontraron períodos';
      }
    } catch (e) {
      print('❌ Error en loadPeriods: $e');
      errorMessage.value = 'Error al cargar períodos: $e';
      periods.clear();
      filteredPeriods.clear();
    } finally {
      loading.value = false;
    }
  }

  Future<void> deletePeriod(int id) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar este período?'),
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
      final response = await periodsProvider.deletePeriod(id);
      if (response.success == true) {
        Get.snackbar(
          '✅ Período Eliminado',
          'El período ha sido eliminado correctamente',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          snackPosition: SnackPosition.TOP,
          margin: const EdgeInsets.all(10),
          borderRadius: 10,
        );
        await loadPeriods();
      } else {
        Get.snackbar(
          '❌ Error al Eliminar',
          response.message ?? 'No se pudo eliminar el período',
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
        'Ocurrió un problema al eliminar el período: $e',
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

