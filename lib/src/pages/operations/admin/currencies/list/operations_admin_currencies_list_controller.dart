import 'package:get/get.dart';
import '../../../../../models/currency.dart';
import '../../../../../providers/currency_provider.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class OperationsAdminCurrenciesListController extends GetxController {
  final CurrencyProvider currencyProvider = CurrencyProvider();

  RxList<Currency> currencies = <Currency>[].obs;
  RxBool loading = false.obs;
  RxString errorMessage = ''.obs;
  final searchController = TextEditingController();
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    print('OperationsAdminCurrenciesListController inicializado');
    searchController.addListener(_onSearchChanged);
    loadCurrencies();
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
      loadCurrencies(query: searchController.text);
    });
  }

  Future<void> loadCurrencies({String? query}) async {
    loading.value = true;
    errorMessage.value = '';
    print('🔄 Llamando a loadCurrencies() con query: $query');

    try {
      final result = await currencyProvider.getAll();
      
      // Filtrar localmente si hay query (o implementar búsqueda en servidor si el backend lo soporta)
      List<Currency> filtered = result;
      if (query != null && query.isNotEmpty) {
        final searchLower = query.toLowerCase();
        filtered = result.where((currency) {
          return (currency.name?.toLowerCase().contains(searchLower) ?? false) ||
                 (currency.codigo?.toLowerCase().contains(searchLower) ?? false) ||
                 (currency.signo?.toLowerCase().contains(searchLower) ?? false);
        }).toList();
      }

      print('📊 Monedas recibidas: ${filtered.length}');
      currencies.assignAll(filtered);
      currencies.refresh();

      if (filtered.isEmpty) {
        errorMessage.value = 'No se encontraron monedas';
        print('⚠️ No se encontraron monedas');
      } else {
        print('✅ Monedas cargadas exitosamente');
      }

    } catch (e) {
      print('❌ Error en loadCurrencies: $e');
      errorMessage.value = 'Error al cargar monedas: $e';
      currencies.clear();
    } finally {
      loading.value = false;
      update();
    }
  }

  Future<void> deleteCurrency(int id) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar esta moneda?'),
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
      print('🗑️ Confirmado eliminar moneda: $id');
      loading.value = true;

      try {
        final response = await currencyProvider.deleteCurrency(id);

        if (response.success == true) {
          print('✅ Moneda eliminada exitosamente');
          Get.snackbar(
            '✅ Moneda Eliminada',
            'La moneda ha sido eliminada correctamente',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
            snackPosition: SnackPosition.TOP,
            margin: const EdgeInsets.all(10),
            borderRadius: 10,
          );
          loadCurrencies();
        } else {
          print('❌ Error al eliminar moneda: ${response.message}');
          Get.snackbar(
            '❌ Error al Eliminar',
            response.message ?? 'No se pudo eliminar la moneda',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
            snackPosition: SnackPosition.TOP,
            margin: const EdgeInsets.all(10),
            borderRadius: 10,
          );
        }
      } catch (e) {
        print('❌ Excepción al eliminar moneda: $e');
        Get.snackbar(
          '❌ Error Inesperado',
          'Ocurrió un problema al eliminar la moneda: $e',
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

  void clearSearch() {
    searchController.clear();
    loadCurrencies();
  }
}
