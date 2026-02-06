import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/customer.dart';
import '../../../../../models/group.dart';
import '../../../../../models/leader_select_option.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/customers_provider.dart';
import '../../../../../providers/groups_provider.dart';
import '../../../../../providers/leaders_provider.dart';

class OperationsAdminGroupsEditController extends GetxController {
  final GroupsProvider groupsProvider = GroupsProvider();
  final LeadersProvider leadersProvider = LeadersProvider();
  final CustomersProvider customersProvider = CustomersProvider();

  final TextEditingController nameController = TextEditingController();

  RxBool isActive = true.obs;
  RxBool isLoading = false.obs;

  RxnInt selectedLeaderId = RxnInt();
  RxList<LeaderSelectOption> leaders = <LeaderSelectOption>[].obs;

  RxList<int> selectedCustomerIds = <int>[].obs;
  RxList<Customer> selectedCustomers = <Customer>[].obs;

  Group? group;

  @override
  void onInit() {
    super.onInit();
    group = Get.arguments as Group?;
    _loadLeaders();
    _loadGroupDetail();
  }

  Future<void> _loadLeaders() async {
    try {
      final result = await leadersProvider.getLeadersForSelect();
      leaders.assignAll(result);
      leaders.refresh();
      update();
    } catch (_) {}
  }

  Future<void> _loadGroupDetail() async {
    if (group?.id == null) return;
    try {
      final detail = await groupsProvider.getGroupById(group!.id!);
      if (detail == null) return;

      group = detail;
      nameController.text = detail.name ?? '';
      isActive.value = detail.isActive ?? true;
      selectedLeaderId.value = detail.leaderId;

      final customers = detail.customers ?? <Customer>[];
      selectedCustomers.assignAll(customers);
      selectedCustomerIds.assignAll(
        customers
            .map((c) => int.tryParse(c.id ?? ''))
            .whereType<int>()
            .toList(),
      );
      selectedCustomers.refresh();
      selectedCustomerIds.refresh();
      update();
    } catch (e) {
      print('Error al cargar detalle de grupo: $e');
    }
  }

  bool isValidForm() {
    if (group?.id == null) {
      Get.snackbar('Error', 'No se encontró el grupo a editar');
      return false;
    }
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

  Future<void> updateGroup() async {
    if (!isValidForm()) return;

    isLoading.value = true;
    try {
      final updated = Group(
        id: group!.id,
        name: nameController.text.trim(),
        leaderId: selectedLeaderId.value,
        isActive: isActive.value,
      );

      final ResponseApi response = await groupsProvider.updateGroup(
        group!.id!,
        updated,
        customerIds: selectedCustomerIds.toList(),
      );

      if (response.success == true) {
        Get.back(result: true);
        return;
      }

      Get.snackbar(
        '❌ Error al Actualizar',
        response.message ?? 'No se pudo actualizar el grupo',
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

