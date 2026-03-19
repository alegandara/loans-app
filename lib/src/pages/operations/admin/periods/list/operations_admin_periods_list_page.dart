import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/period.dart';
import '../../../../home/home_page.dart';
import 'operations_admin_periods_list_controller.dart';

class OperationsAdminPeriodsListPage extends StatelessWidget {
  const OperationsAdminPeriodsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<OperationsAdminPeriodsListController>()) {
      Get.put(OperationsAdminPeriodsListController());
    }
    final OperationsAdminPeriodsListController con = Get.find<OperationsAdminPeriodsListController>();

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
                  'Períodos',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refrescar',
                  onPressed: () => con.loadPeriods(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GetBuilder<OperationsAdminPeriodsListController>(
              builder: (con) => TextField(
                controller: con.searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre o días',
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
          Expanded(
            child: _buildPeriodsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "periods_fab",
        onPressed: () => _createPeriod(con),
        backgroundColor: Colors.cyan[600],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Crear Período'),
      ),
    ),
    );
  }

  Widget _buildPeriodsList() {
    return GetBuilder<OperationsAdminPeriodsListController>(
      builder: (con) {
        if (con.loading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Cargando períodos...'),
              ],
            ),
          );
        }

        if (con.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  con.errorMessage.value,
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => con.loadPeriods(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (con.periods.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_month, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No hay períodos registrados',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Presiona el botón + para crear un nuevo período',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        if (con.filteredPeriods.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No se encontraron resultados',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                SizedBox(height: 8),
                Text(
                  'Intenta con otros términos de búsqueda',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => con.loadPeriods(),
          child: ListView.separated(
            itemCount: con.filteredPeriods.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            padding: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
            itemBuilder: (context, index) {
              final period = con.filteredPeriods[index];
              return _buildPeriodCard(context, period, con);
            },
          ),
        );
      },
    );
  }

  Widget _buildPeriodCard(
    BuildContext context,
    Period period,
    OperationsAdminPeriodsListController controller,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.cyan[100],
          child: Icon(Icons.calendar_month, color: Colors.cyan[700]),
        ),
        title: Text(
          period.name ?? 'Sin nombre',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (period.days != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Días: ${period.days}'),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue, size: 22),
              onPressed: () => _editPeriod(period, controller),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
              onPressed: () {
                if (period.id != null) {
                  controller.deletePeriod(period.id!);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editPeriod(Period period, OperationsAdminPeriodsListController con) async {
    final result = await Get.toNamed(
      '/admin/periods/edit',
      arguments: period,
    );
    await Future.delayed(const Duration(milliseconds: 300));

    if (result == true) {
      Get.snackbar(
        '✅ Período Actualizado',
        'El período se ha actualizado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
      await con.loadPeriods();
    }
  }

  Future<void> _createPeriod(OperationsAdminPeriodsListController con) async {
    final result = await Get.toNamed('/admin/periods/create');
    await Future.delayed(const Duration(milliseconds: 300));

    if (result == true) {
      Get.snackbar(
        '✅ Período Creado',
        'El período se ha creado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
      await con.loadPeriods();
    }
  }
}
