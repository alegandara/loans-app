import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../../models/customer.dart';
import '../../../../../providers/customers_provider.dart';
import '../../../../../providers/loans_provider.dart';

class OperationsAdminCustomersListController extends GetxController {
  final CustomersProvider customersProvider = CustomersProvider();
  final LoansProvider loansProvider = LoansProvider();

  RxList<Customer> customers = <Customer>[].obs;
  RxInt totalCustomers = 0.obs;
  RxBool loading = false.obs;
  RxString errorMessage = ''.obs;
  final searchController = TextEditingController();
  Timer? _searchDebounce;

  String? get messengerId => GetStorage().read('_messenger_id')?.toString();
  String get userName => GetStorage().read('_user_name') ?? 'Usuario';
  String get userLastname => GetStorage().read('_user_lastname') ?? '';
  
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
    update();
    print('🔄 Llamando a loadCustomers() con búsqueda: $searchQuery');

    final mid = messengerId;
    if (mid == null || mid.isEmpty) {
      errorMessage.value = 'No hay cobrador asignado. Inicia sesión nuevamente.';
      customers.clear();
      totalCustomers.value = 0;
      loading.value = false;
      update();
      return;
    }

    try {
      String? name;
      String? vat;

      if (searchQuery != null && searchQuery.isNotEmpty) {
        final isNumeric = RegExp(r'^\d+$').hasMatch(searchQuery);
        if (isNumeric) {
          vat = searchQuery;
        } else {
          name = searchQuery;
        }
      }

      final result = await customersProvider.getByMessengerId(mid, name: name, vat: vat);
      var list = List<Customer>.from(result.customers);

      // Sin búsqueda: incluir clientes que vienen en préstamos del mensajero pero no en
      // GET customers/by-messenger (p. ej. messenger_id desincronizado en BD).
      if (searchQuery == null || searchQuery.isEmpty) {
        try {
          final loansResult = await loansProvider.getByMessengerId(mid);
          final byId = <String, Customer>{
            for (final c in list)
              if (c.id != null && c.id!.isNotEmpty) c.id!: c,
          };
          for (final loan in loansResult.loans) {
            final cl = loan.client;
            if (cl != null && cl.id != null && cl.id!.isNotEmpty) {
              byId.putIfAbsent(cl.id!, () => cl);
              continue;
            }
            final cid = loan.clientId;
            if (cid != null) {
              final key = cid.toString();
              byId.putIfAbsent(
                key,
                () => Customer(id: key, name: 'Cliente #$key'),
              );
            }
          }
          list = byId.values.toList()
            ..sort((a, b) => (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()));
        } catch (e) {
          print('⚠️ No se pudieron fusionar clientes desde préstamos: $e');
        }
      }

      // Filtro client-side si la API no aplicó búsqueda
      if (searchQuery != null && searchQuery.isNotEmpty && list.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        list = list.where((c) {
          final n = (c.name ?? '').toLowerCase();
          final v = (c.vat ?? '').toLowerCase();
          return n.contains(q) || v.contains(q);
        }).toList();
      }

      customers.assignAll(list);
      totalCustomers.value = list.length;
      customers.refresh();

      if (list.isEmpty) {
        if (searchQuery != null && searchQuery.isNotEmpty) {
          errorMessage.value = 'No se encontraron clientes con "$searchQuery"';
        } else {
          errorMessage.value = 'No hay clientes asignados a este cobrador';
        }
      } else {
        errorMessage.value = '';
      }
    } catch (e) {
      print('❌ Error en loadCustomers: $e');
      errorMessage.value = 'Error al cargar clientes: $e';
      customers.clear();
      totalCustomers.value = 0;
    } finally {
      loading.value = false;
      update();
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
