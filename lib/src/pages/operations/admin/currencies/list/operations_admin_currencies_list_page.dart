import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'operations_admin_currencies_list_controller.dart';
import '../../../../../models/currency.dart';
import '../edit/operations_admin_currencies_edit_page.dart';
import '../create/operations_admin_currencies_create_page.dart';

class OperationsAdminCurrenciesListPage extends StatelessWidget {
  final OperationsAdminCurrenciesListController con = Get.find<OperationsAdminCurrenciesListController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header con título y botón de refrescar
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
                const Text(
                  'Monedas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refrescar',
                  onPressed: () {
                    con.loadCurrencies();
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GetBuilder<OperationsAdminCurrenciesListController>(
              builder: (con) => TextField(
                controller: con.searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre, código o signo',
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
            child: _buildCurrencyList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "currencies_fab",
        onPressed: () => _createCurrency(),
        backgroundColor: Colors.orange[600],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Crear Moneda'),
      ),
    );
  }

  Widget _buildCurrencyList() {
    return GetBuilder<OperationsAdminCurrenciesListController>(
      builder: (con) {
        if (con.loading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Cargando monedas...'),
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
                  onPressed: () => con.loadCurrencies(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }
        
        if (con.currencies.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.attach_money, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No hay monedas registradas',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Presiona el botón + para crear una nueva moneda',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        
        return RefreshIndicator(
          onRefresh: () async => con.loadCurrencies(),
          child: ListView.separated(
            itemCount: con.currencies.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            padding: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
            itemBuilder: (context, index) {
              final currency = con.currencies[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                elevation: 1,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange[100],
                    child: Icon(Icons.attach_money, color: Colors.orange[700]),
                  ),
                  title: Text(
                    currency.name ?? 'Sin nombre',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (currency.codigo != null && currency.codigo!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('Código: ${currency.codigo}'),
                        ),
                      if (currency.signo != null && currency.signo!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text('Signo: ${currency.signo}'),
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue, size: 22),
                        onPressed: () => _editCurrency(currency),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                        onPressed: () {
                          if (currency.id != null) {
                            con.deleteCurrency(currency.id!);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _editCurrency(Currency currency) async {
    final result = await Get.toNamed(
      '/admin/currencies/edit',
      arguments: currency,
    );
    // Esperar un momento para que la navegación se complete
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Si se actualizó exitosamente (result == true), mostrar mensaje y recargar
    if (result == true) {
      Get.snackbar(
        '✅ Moneda Actualizada',
        'La moneda se ha actualizado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
      print('🔄 Regresando de edición exitosa, recargando lista...');
    }
    
    // Siempre recargar cuando regresa
    await con.loadCurrencies();
    // Forzar actualización del GetBuilder
    con.update();
  }

  Future<void> _createCurrency() async {
    final result = await Get.toNamed('/admin/currencies/create');
    await Future.delayed(const Duration(milliseconds: 300));
    
    if (result == true) {
      Get.snackbar(
        '✅ Moneda Creada',
        'La moneda se ha creado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
      print('🔄 Regresando de creación exitosa, recargando lista...');
    }
    
    await con.loadCurrencies();
    con.update();
  }
}
