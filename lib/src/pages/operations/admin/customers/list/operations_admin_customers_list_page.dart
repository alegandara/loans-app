import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'operations_admin_customers_list_controller.dart';
import '../../../../../models/customer.dart';
import '../create/operations_admin_customers_create_page.dart';

class OperationsAdminCustomersListPage extends StatelessWidget {
  final OperationsAdminCustomersListController con = Get.find<OperationsAdminCustomersListController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header con usuario, cobrador y contador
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Clientes',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Refrescar',
                      onPressed: () => con.loadCustomers(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                GetBuilder<OperationsAdminCustomersListController>(
                  builder: (c) {
                    final name = '${c.userName} ${c.userLastname}'.trim();
                    final mid = c.messengerId;
                    final total = c.totalCustomers.value;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mid != null && mid.isNotEmpty
                              ? '$name, Cobrador Num: $mid'
                              : name,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$total clientes asignados',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GetBuilder<OperationsAdminCustomersListController>(
              builder: (con) => TextField(
                controller: con.searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre o RUC/DNI',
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
            child: _buildCustomerList(),
          ),
        ],
      ),
              floatingActionButton: FloatingActionButton.extended(
                heroTag: "customers_fab",
                onPressed: () => _createCustomer(),
                icon: const Icon(Icons.add),
                label: const Text('Crear Cliente'),
              ),
    );
  }

  Widget _buildCustomerList() {
    return GetBuilder<OperationsAdminCustomersListController>(
      builder: (con) {
        if (con.loading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Cargando clientes...'),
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
                  onPressed: () => con.loadCustomers(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }
        
        if (con.customers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'No hay clientes registrados',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Presiona el botón + para crear un nuevo cliente',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        
              if (con.customers.isEmpty && !con.loading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey),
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
        
        return ListView.separated(
                  itemCount: con.customers.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  padding: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
                  itemBuilder: (context, index) {
                    final customer = con.customers[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              elevation: 1,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: Colors.blue,
                  backgroundImage: (customer.photoUrl != null && customer.photoUrl!.isNotEmpty)
                      ? NetworkImage(customer.photoUrl!)
                      : null,
                  child: (customer.photoUrl == null || customer.photoUrl!.isEmpty)
                      ? Text(
                          customer.name?.substring(0, 1).toUpperCase() ?? '?',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
                title: Text(
                  customer.name ?? 'Sin nombre',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (customer.vat != null && customer.vat!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('RUC/DNI: ${customer.vat}'),
                      ),
                    if (customer.phone != null && customer.phone!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text('Teléfono: ${customer.phone}'),
                      ),
                    if (customer.email != null && customer.email!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text('Email: ${customer.email}'),
                      ),
                    if (customer.address != null && customer.address!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text('Dirección: ${customer.address}'),
                      ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue, size: 22),
                      onPressed: () => _editCustomer(customer),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                      onPressed: () {
                        con.deleteCustomer(customer.id.toString());
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _editCustomer(Customer customer) async {
    final result = await Get.toNamed(
      '/admin/customers/edit',
      arguments: customer,
    );
    await Future.delayed(const Duration(milliseconds: 300));
    if (result == true) {
      Get.snackbar(
        '✅ Cliente Actualizado',
        'Los datos del cliente se han guardado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
      );
    }
    await con.loadCustomers();
    con.update();
  }

  Future<void> _createCustomer() async {
    final result = await Get.toNamed('/admin/customers/create');
    await Future.delayed(const Duration(milliseconds: 300));
    if (result == true) {
      Get.snackbar(
        '✅ Cliente Creado',
        'El cliente se ha creado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
      );
    }
    await con.loadCustomers();
    con.update();
  }
}
