import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'operations_admin_terms_create_controller.dart';

class OperationsAdminTermsCreatePage extends StatelessWidget {
  const OperationsAdminTermsCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Asegurar que el controlador esté disponible
    if (!Get.isRegistered<OperationsAdminTermsCreateController>()) {
      Get.put(OperationsAdminTermsCreateController());
    }
    final OperationsAdminTermsCreateController con = Get.find<OperationsAdminTermsCreateController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Término'),
        backgroundColor: Colors.purple[600],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nuevo Término de Pago',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: con.codigoController,
                      maxLength: 3,
                      decoration: InputDecoration(
                        labelText: 'Código (3 caracteres) *',
                        prefixIcon: const Icon(Icons.code, color: Colors.purple),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Colors.purple, width: 2),
                        ),
                        helperText: 'Código alfanumérico de 3 caracteres',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: con.nameController,
                      decoration: InputDecoration(
                        labelText: 'Nombre *',
                        prefixIcon: const Icon(Icons.schedule, color: Colors.purple),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Colors.purple, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: con.daysToPayController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Días de Pago *',
                        prefixIcon: const Icon(Icons.calendar_today, color: Colors.purple),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Colors.purple, width: 2),
                        ),
                        helperText: 'Número de días para el pago',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.cancel),
                    label: const Text('Cancelar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Obx(() => ElevatedButton.icon(
                    onPressed: con.isLoading.value ? null : con.createTerms,
                    icon: con.isLoading.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(Icons.add),
                    label: Text(con.isLoading.value ? 'Creando...' : 'Crear Término'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
