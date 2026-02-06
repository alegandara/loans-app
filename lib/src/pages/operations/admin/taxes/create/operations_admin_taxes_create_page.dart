import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'operations_admin_taxes_create_controller.dart';

class OperationsAdminTaxesCreatePage extends StatelessWidget {
  const OperationsAdminTaxesCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final OperationsAdminTaxesCreateController con = Get.find<OperationsAdminTaxesCreateController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Impuesto'),
        backgroundColor: Colors.red[600],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: con.nameController,
                  decoration: InputDecoration(
                    labelText: 'Nombre *',
                    hintText: 'Ej: IGV',
                    prefixIcon: const Icon(Icons.receipt_long),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: con.percentageController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Porcentaje *',
                    hintText: 'Ej: 18.00',
                    prefixIcon: const Icon(Icons.percent),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() => SwitchListTile(
                  value: con.isActive.value,
                  onChanged: (v) => con.isActive.value = v,
                  title: const Text('Activo'),
                  subtitle: Text(con.isActive.value ? 'El impuesto estará disponible' : 'El impuesto estará inactivo'),
                  contentPadding: EdgeInsets.zero,
                )),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close),
                        label: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Obx(() => ElevatedButton.icon(
                        onPressed: con.isLoading.value ? null : () => con.createTax(),
                        icon: con.isLoading.value
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save),
                        label: Text(con.isLoading.value ? 'Guardando...' : 'Crear'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      )),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

