import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'operations_admin_companies_edit_controller.dart';

class OperationsAdminCompaniesEditPage extends StatelessWidget {
  const OperationsAdminCompaniesEditPage({super.key});

  @override
  Widget build(BuildContext context) {
    final OperationsAdminCompaniesEditController con = Get.put(OperationsAdminCompaniesEditController());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Empresa'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Obx(() => Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: con.nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    prefixIcon: Icon(Icons.business),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: con.addressController,
                  decoration: const InputDecoration(
                    labelText: 'Dirección',
                    prefixIcon: Icon(Icons.location_on),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: con.vatController,
                  decoration: const InputDecoration(
                    labelText: 'VAT/RUC',
                    prefixIcon: Icon(Icons.numbers),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: con.apiMigoController,
                  decoration: const InputDecoration(
                    labelText: 'API Migo',
                    prefixIcon: Icon(Icons.api),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: con.apiAppController,
                  decoration: const InputDecoration(
                    labelText: 'API App',
                    prefixIcon: Icon(Icons.apps),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: con.isLoading.value ? null : con.updateCompany,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Guardar Cambios', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
          if (con.isLoading.value)
            Container(
              color: Colors.black.withValues(alpha: 0.2),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      )),
    );
  }
}
