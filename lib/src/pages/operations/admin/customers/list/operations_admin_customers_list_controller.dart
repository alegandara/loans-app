import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../../models/customer.dart';
import '../../../../../providers/customers_provider.dart';

class OperationsAdminCustomersListController extends GetxController {
  final CustomersProvider customersProvider = CustomersProvider();

  RxList<Customer> customers = <Customer>[].obs;
  RxBool loading = false.obs;
  RxString errorMessage = ''.obs;
  final searchController = TextEditingController();
  Timer? _searchDebounce;
  
  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    super.onInit();
    print('OperationsAdminCustomersListController inicializado');
    // Escuchar cambios en el campo de búsqueda
    searchController.addListener(_onSearchChanged);
    loadCustomers();
  }

  void _onSearchChanged() {
    // Cancelar el timer anterior si existe
    _searchDebounce?.cancel();
    
    // Crear un nuevo timer con delay de 500ms
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      final query = searchController.text.trim();
      loadCustomers(searchQuery: query);
    });
  }

  Future<void> loadCustomers({String? searchQuery}) async {
    loading.value = true;
    errorMessage.value = '';
    print('🔄 Llamando a loadCustomers() con búsqueda: $searchQuery');
    
    try {
      String? name;
      String? vat;
      
      // Si hay búsqueda, determinar si es numérico (vat) o texto (name)
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final isNumeric = RegExp(r'^\d+$').hasMatch(searchQuery);
        if (isNumeric) {
          vat = searchQuery;
          print('🔍 Búsqueda numérica detectada, buscando por VAT: $vat');
        } else {
          name = searchQuery;
          print('🔍 Búsqueda de texto detectada, buscando por nombre: $name');
        }
      }
      
      final result = await customersProvider.getAll(name: name, vat: vat);
      print('📊 Clientes recibidos: ${result.length}');
      print('📋 Nombres de clientes: ${result.map((c) => c.name).toList()}');
      
      customers.assignAll(result);
      customers.refresh();
      
      if (result.isEmpty) {
        if (searchQuery != null && searchQuery.isNotEmpty) {
          errorMessage.value = 'No se encontraron clientes con "$searchQuery"';
        } else {
          errorMessage.value = 'No se encontraron clientes';
        }
        print('⚠️ No se encontraron clientes');
      } else {
        print('✅ Clientes cargados exitosamente');
      }
      
    } catch (e) {
      print('❌ Error en loadCustomers: $e');
      errorMessage.value = 'Error al cargar clientes: $e';
      customers.clear();
    } finally {
      loading.value = false;
      update(); // Forzar reconstrucción de la UI después de cambiar loading
      print('🔄 UI actualizada después de cargar clientes');
    }
  }

  Future<void> deleteCustomer(String customerId) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar este cliente?'),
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
      print('🗑️ Confirmado eliminar cliente: $customerId');
      loading.value = true;
      
      try {
        final response = await customersProvider.deleteCustomer(customerId);
        
        if (response.success == true) {
          print('✅ Cliente eliminado exitosamente');
          Get.snackbar(
            '✅ Cliente Eliminado',
            'El cliente ha sido eliminado correctamente',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: Duration(seconds: 3),
            snackPosition: SnackPosition.TOP,
            margin: EdgeInsets.all(10),
            borderRadius: 10,
          );
          loadCustomers(); // Recargar la lista
        } else {
          print('❌ Error al eliminar cliente: ${response.message}');
          Get.snackbar(
            '❌ Error al Eliminar',
            response.message ?? 'No se pudo eliminar el cliente',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: Duration(seconds: 4),
            snackPosition: SnackPosition.TOP,
            margin: EdgeInsets.all(10),
            borderRadius: 10,
          );
        }
      } catch (e) {
        print('❌ Excepción al eliminar cliente: $e');
        Get.snackbar(
          '❌ Error Inesperado',
          'Ocurrió un problema al eliminar el cliente: $e',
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
  
  void clearSearch() {
    searchController.clear();
    loadCustomers();
  }
}
