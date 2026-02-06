import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/group.dart';
import '../../../../../providers/groups_provider.dart';

class OperationsAdminGroupsListController extends GetxController {
  final GroupsProvider groupsProvider = GroupsProvider();

  RxList<Group> groups = <Group>[].obs;
  RxList<Group> filteredGroups = <Group>[].obs;
  RxBool loading = false.obs;
  RxString errorMessage = ''.obs;

  final searchController = TextEditingController();
  RxString searchQuery = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onSearchChanged);
    ever(searchQuery, (_) => loadGroups(name: searchQuery.value));
    loadGroups();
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

  void clearSearch() {
    searchQuery.value = '';
    searchController.clear();
  }

  Future<void> loadGroups({String? name}) async {
    loading.value = true;
    errorMessage.value = '';

    try {
      final params = <String, dynamic>{
        'per_page': 200,
        'sort_by': 'name',
        'sort_order': 'asc',
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      };

      final result = await groupsProvider.getAll(params);
      groups.assignAll(result);
      filteredGroups.assignAll(result);
      groups.refresh();
      filteredGroups.refresh();
      update();

      if (result.isEmpty) {
        errorMessage.value = 'No se encontraron grupos';
      }
    } catch (e) {
      errorMessage.value = 'Error al cargar grupos: $e';
      groups.clear();
      filteredGroups.clear();
    } finally {
      loading.value = false;
    }
  }

  Future<void> deleteGroup(int id) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar este grupo?'),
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
      final response = await groupsProvider.deleteGroup(id);
      if (response.success == true) {
        Get.snackbar(
          '✅ Grupo eliminado',
          response.message ?? 'El grupo se eliminó correctamente',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
          snackPosition: SnackPosition.TOP,
          margin: const EdgeInsets.all(10),
          borderRadius: 10,
        );
        await loadGroups(name: searchQuery.value);
      } else {
        Get.snackbar(
          '❌ No se pudo eliminar',
          response.message ?? 'No se pudo eliminar el grupo',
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

