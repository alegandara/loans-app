import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'operations_admin_loans_create_controller.dart';
import '../details/operations_admin_loan_details_page.dart';

class OperationsAdminLoansCreatePage extends StatelessWidget {
  const OperationsAdminLoansCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OperationsAdminLoansCreateController>(
      init: OperationsAdminLoansCreateController(),
      builder: (controller) => Scaffold(
        appBar: AppBar(
          title: Text(controller.editingLoan != null ? 'Editar Préstamo' : 'Nuevo Préstamo'),
          backgroundColor: Colors.indigo[600],
          foregroundColor: Colors.white,
        ),
        body: controller.loading.value && controller.customers.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (controller.editingLoan != null) ...[
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: controller.loading.value
                                  ? null
                                  : () async {
                                      await Get.to(
                                        () => const OperationsAdminLoanDetailsPage(),
                                        arguments: controller.editingLoan,
                                      );
                                    },
                              icon: const Icon(Icons.list),
                              label: const Text('Ver Cuotas'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueGrey,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: controller.loading.value ? null : controller.generatePaymentLines,
                              icon: const Icon(Icons.auto_fix_high),
                              label: const Text('Generar líneas'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: controller.loading.value ? null : controller.closeLoanIfPaid,
                          icon: const Icon(Icons.lock),
                          label: const Text('Cerrar préstamo (si está pagado)'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange[700],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    // Cliente
                    Obx(() => DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Cliente *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      value: controller.selectedClientId.value.isEmpty
                          ? null
                          : controller.selectedClientId.value,
                      items: [
                        const DropdownMenuItem(value: '', child: Text('Seleccionar cliente')),
                        ...controller.customers.map((customer) => DropdownMenuItem(
                              value: customer.id,
                              child: Text(customer.name ?? 'Sin nombre'),
                            )),
                      ],
                      onChanged: (value) {
                        controller.selectedClientId.value = value ?? '';
                      },
                    )),
                    
                    const SizedBox(height: 20),
                    
                    // Monto del préstamo
                    TextField(
                      controller: controller.loanAmountController,
                      decoration: const InputDecoration(
                        labelText: 'Monto del Préstamo *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                        helperText: 'Ingresa el monto del préstamo',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => controller.onLoanAmountChanged(),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Impuesto
                    Obx(() => DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Impuesto *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.receipt),
                      ),
                      value: controller.selectedTaxId.value.isEmpty
                          ? null
                          : controller.selectedTaxId.value,
                      items: [
                        const DropdownMenuItem(value: '', child: Text('Seleccionar impuesto')),
                        ...controller.taxes.map((tax) => DropdownMenuItem(
                              value: tax.id.toString(),
                              child: Text('${tax.name} (${tax.percentage}%)'),
                            )),
                      ],
                      onChanged: controller.onTaxChanged,
                    )),
                    
                    const SizedBox(height: 20),
                    
                    // Período
                    Obx(() => DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Período *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_month),
                      ),
                      value: controller.selectedPeriodId.value.isEmpty
                          ? null
                          : controller.selectedPeriodId.value,
                      items: [
                        const DropdownMenuItem(value: '', child: Text('Seleccionar período')),
                        ...controller.periods.map((period) => DropdownMenuItem(
                              value: period.id.toString(),
                              child: Text('${period.name} (${period.days} días)'),
                            )),
                      ],
                      onChanged: (value) {
                        controller.selectedPeriodId.value = value ?? '';
                      },
                    )),
                    
                    const SizedBox(height: 20),
                    
                    // Término (opcional)
                    Obx(() => DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Término de Pago (Opcional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.schedule),
                      ),
                      value: controller.selectedTermId.value.isEmpty
                          ? null
                          : controller.selectedTermId.value,
                      items: [
                        const DropdownMenuItem(value: '', child: Text('Sin término')),
                        ...controller.terms.map((term) => DropdownMenuItem(
                              value: term.id.toString(),
                              child: Text('${term.name} (${term.daysToPay} días)'),
                            )),
                      ],
                      onChanged: (value) {
                        controller.selectedTermId.value = value ?? '';
                      },
                    )),
                    
                    const SizedBox(height: 20),
                    
                    // Número de cuotas
                    TextField(
                      controller: controller.quotasController,
                      decoration: const InputDecoration(
                        labelText: 'Número de Cuotas *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.receipt_long),
                        helperText: 'Número de pagos a realizar',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => controller.onQuotasChanged(),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Fecha
                    TextField(
                      controller: controller.dateController,
                      decoration: const InputDecoration(
                        labelText: 'Fecha',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (date != null) {
                          controller.dateController.text =
                              DateFormat('dd-MM-yyyy').format(date);
                        }
                      },
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Montos calculados
                    Obx(() => Card(
                      color: Colors.blue.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Resumen de Cálculos',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildCalculatedRow(
                              'Monto del Préstamo',
                              controller.loanAmountController.text.isEmpty
                                  ? '0.00'
                                  : NumberFormat.currency(symbol: '\$', decimalDigits: 2)
                                      .format(double.tryParse(controller.loanAmountController.text) ?? 0),
                            ),
                            _buildCalculatedRow(
                              'Interés/Ganancia',
                              NumberFormat.currency(symbol: '\$', decimalDigits: 2)
                                  .format(controller.profilAmount.value),
                            ),
                            _buildCalculatedRow(
                              'Total a Pagar',
                              NumberFormat.currency(symbol: '\$', decimalDigits: 2)
                                  .format(controller.totalAmount.value),
                              isTotal: true,
                            ),
                            _buildCalculatedRow(
                              'Monto por Cuota',
                              NumberFormat.currency(symbol: '\$', decimalDigits: 2)
                                  .format(controller.payAmount.value),
                            ),
                          ],
                        ),
                      ),
                    )),
                    
                    const SizedBox(height: 30),
                    
                    // Botón de guardar
                    Obx(() => SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: controller.loading.value ? null : controller.saveLoan,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo[600],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: controller.loading.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                controller.editingLoan != null
                                    ? 'Actualizar Préstamo'
                                    : 'Crear Préstamo',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    )),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCalculatedRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: FontWeight.bold,
              color: isTotal ? Colors.indigo[700] : Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }
}
