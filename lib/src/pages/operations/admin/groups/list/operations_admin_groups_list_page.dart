import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/group.dart';
import '../../../../home/home_page.dart';
import 'operations_admin_groups_list_controller.dart';

class OperationsAdminGroupsListPage extends StatelessWidget {
  const OperationsAdminGroupsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<OperationsAdminGroupsListController>()) {
      Get.put(OperationsAdminGroupsListController(), permanent: true);
    }
    final OperationsAdminGroupsListController con = Get.find<OperationsAdminGroupsListController>();

    void _goHome() => Get.offAll(() => const HomePage());

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goHome();
      },
      child: Scaffold(
      body: Column(
        children: [
          // Header con flecha de regreso (una sola)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 2,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _goHome,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(Icons.arrow_back),
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Grupos',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refrescar',
                  onPressed: () => con.loadGroups(name: con.searchQuery.value),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GetBuilder<OperationsAdminGroupsListController>(
              builder: (con) => TextField(
                controller: con.searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: con.searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: con.clearSearch,
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                ),
              ),
            ),
          ),
          Expanded(child: _buildGroupsList(con)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "groups_fab",
        onPressed: () => _createGroup(con),
        backgroundColor: Colors.teal[600],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Crear Grupo'),
      ),
    ),
    );
  }

  Widget _buildGroupsList(OperationsAdminGroupsListController controller) {
    return GetBuilder<OperationsAdminGroupsListController>(
      builder: (con) {
        if (con.loading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Cargando grupos...'),
              ],
            ),
          );
        }

        if (con.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                const SizedBox(height: 16),
                Text(
                  con.errorMessage.value,
                  style: TextStyle(fontSize: 16, color: Colors.red[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => con.loadGroups(name: con.searchQuery.value),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (con.groups.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.group_outlined, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No hay grupos registrados',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Presiona el botón + para crear un nuevo grupo',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => con.loadGroups(name: con.searchQuery.value),
          child: ListView.separated(
            itemCount: con.groups.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            padding: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
            itemBuilder: (context, index) {
              final g = con.groups[index];
              return _buildGroupCard(g, con);
            },
          ),
        );
      },
    );
  }

  Widget _buildGroupCard(Group group, OperationsAdminGroupsListController con) {
    final active = group.isActive ?? true;
    final count = group.customersCount ?? group.customers?.length;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.teal[100],
          child: Icon(Icons.group, color: Colors.teal[700]),
        ),
        title: Text(
          group.name ?? 'Sin nombre',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(active ? 'Activo' : 'Inactivo'),
            ),
            if (group.leaderName != null && group.leaderName!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('Jefe: ${group.leaderName}'),
              ),
            if (count != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('Participantes: $count'),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue, size: 22),
              onPressed: () => _editGroup(group, con),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
              onPressed: () {
                if (group.id != null) {
                  con.deleteGroup(group.id!);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createGroup(OperationsAdminGroupsListController con) async {
    final result = await Get.toNamed('/admin/groups/create');
    await Future.delayed(const Duration(milliseconds: 250));
    if (result == true) {
      Get.snackbar(
        '✅ Grupo creado',
        'El grupo se ha creado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
      await con.loadGroups(name: con.searchQuery.value);
    }
  }

  Future<void> _editGroup(Group group, OperationsAdminGroupsListController con) async {
    final result = await Get.toNamed('/admin/groups/edit', arguments: group);
    await Future.delayed(const Duration(milliseconds: 250));
    if (result == true) {
      Get.snackbar(
        '✅ Grupo actualizado',
        'El grupo se ha actualizado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
      await con.loadGroups(name: con.searchQuery.value);
    }
  }
}
