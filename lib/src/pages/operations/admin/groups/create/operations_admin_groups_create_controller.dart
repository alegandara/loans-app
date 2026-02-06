import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/customer.dart';
import '../../../../../models/group.dart';
import '../../../../../models/leader_select_option.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/customers_provider.dart';
import '../../../../../providers/groups_provider.dart';
import '../../../../../providers/leaders_provider.dart';

class OperationsAdminGroupsCreateController extends GetxController {
  final GroupsProvider groupsProvider = GroupsProvider();
  final LeadersProvider leadersProvider = LeadersProvider();
  final CustomersProvider customersProvider = CustomersProvider();

  final TextEditingController nameController = TextEditingController();

  RxBool isActive = true.obs;
  RxBool isLoading = false.obs;

  /// leader_id opcional
  RxnInt selectedLeaderId = RxnInt();
  RxList<LeaderSelectOption> leaders = <LeaderSelectOption>[].obs;

  /// Participantes (IDs) a enviar en `customers`
  RxList<int> selectedCustomerIds = <int>[].obs;
  RxList<Customer> selectedCustomers = <Customer>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadLeaders();
  }

  Future<void> _loadLeaders() async {
    try {
      final result = await leadersProvider.getLeadersForSelect();
      leaders.assignAll(result);
      leaders.refresh();
      update();
    } catch (_) {}
  }

  bool isValidForm() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Debes ingresar el nombre del grupo');
      return false;
    }
    return true;
  }

  void removeCustomerById(int id) {
    selectedCustomerIds.remove(id);
    selectedCustomers.removeWhere((c) => int.tryParse(c.id ?? '') == id);
    selectedCustomerIds.refresh();
    selectedCustomers.refresh();
    update();
  }

  void addCustomer(Customer customer) {
    final id = int.tryParse(customer.id ?? '');
    if (id == null) return;
    if (selectedCustomerIds.contains(id)) return;
    selectedCustomerIds.add(id);
    selectedCustomers.add(customer);
    selectedCustomerIds.refresh();
    selectedCustomers.refresh();
    update();
  }

  Future<List<Customer>> searchCustomersByName(String name) async {
    if (name.trim().isEmpty) return [];
    return await customersProvider.getAll(name: name.trim());
  }

  Future<void> createGroup() async {
    if (!isValidForm()) return;

    isLoading.value = true;
    try {
      final group = Group(
        name: nameController.text.trim(),
        leaderId: selectedLeaderId.value,
        isActive: isActive.value,
      );

      final ResponseApi response = await groupsProvider.createGroup(
        group,
        customerIds: selectedCustomerIds.toList(),
      );

      if (response.success == true) {
        Get.back(result: true);
        return;
      }

      Get.snackbar(
        '❌ Error al Crear',
        response.message ?? 'No se pudo crear el grupo',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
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
    super.onClose();
  }
}

