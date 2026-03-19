import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/tax.dart';
import '../../../../home/home_page.dart';
import 'operations_admin_taxes_list_controller.dart';

class OperationsAdminTaxesListPage extends StatelessWidget {
  OperationsAdminTaxesListPage({super.key});

  final OperationsAdminTaxesListController con = Get.find<OperationsAdminTaxesListController>();

  @override
  Widget build(BuildContext context) {
    void _goHome() {
      // Ir al menú principal: limpia la pila y muestra HomePage
      Get.offAll(() => const HomePage());
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goHome();
      },
      child: Scaffold(
      body: Column(
        children: [
          // Header (sin AppBar para evitar dobles flechas si se integra en otro Scaffold)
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
                  'Impuestos',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refrescar',
                  onPressed: () => con.loadTaxes(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GetBuilder<OperationsAdminTaxesListController>(
              builder: (con) => TextField(
                controller: con.searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre o porcentaje',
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
          Expanded(child: _buildTaxesList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "taxes_fab",
        onPressed: () => _createTax(),
        backgroundColor: Colors.red[600],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Crear Impuesto'),
      ),
    ),
    );
  }

  Widget _buildTaxesList() {
    return GetBuilder<OperationsAdminTaxesListController>(
      builder: (con) {
        if (con.loading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Cargando impuestos...'),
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
                  onPressed: () => con.loadTaxes(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (con.taxes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No hay impuestos registrados',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Presiona el botón + para crear un nuevo impuesto',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        if (con.filteredTaxes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.search_off, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'No se encontraron resultados',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Intenta con otros términos de búsqueda',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => con.loadTaxes(),
          child: ListView.separated(
            itemCount: con.filteredTaxes.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            padding: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
            itemBuilder: (context, index) {
              final tax = con.filteredTaxes[index];
              return _buildTaxCard(tax);
            },
          ),
        );
      },
    );
  }

  Widget _buildTaxCard(Tax tax) {
    final pct = (tax.percentage ?? 0).toStringAsFixed(2);
    final active = tax.isActive ?? true;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.red[100],
          child: Icon(Icons.receipt, color: Colors.red[700]),
        ),
        title: Text(
          tax.name ?? 'Sin nombre',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('Porcentaje: $pct%'),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(active ? 'Activo' : 'Inactivo'),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue, size: 22),
              onPressed: () => _editTax(tax),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
              onPressed: () {
                if (tax.id != null) {
                  con.deleteTax(tax.id!);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createTax() async {
    final result = await Get.toNamed('/admin/taxes/create');
    await Future.delayed(const Duration(milliseconds: 250));
    if (result == true) {
      Get.snackbar(
        '✅ Impuesto creado',
        'El impuesto se ha creado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
    }
    await con.loadTaxes();
    con.update();
  }

  Future<void> _editTax(Tax tax) async {
    final result = await Get.toNamed('/admin/taxes/edit', arguments: tax);
    await Future.delayed(const Duration(milliseconds: 250));
    if (result == true) {
      Get.snackbar(
        '✅ Impuesto actualizado',
        'El impuesto se ha actualizado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
    }
    await con.loadTaxes();
    con.update();
  }
}
