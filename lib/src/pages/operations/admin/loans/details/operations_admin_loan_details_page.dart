import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../models/loan_detail.dart';
import 'operations_admin_loan_details_controller.dart';

class OperationsAdminLoanDetailsPage extends StatelessWidget {
  const OperationsAdminLoanDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<OperationsAdminLoanDetailsController>()) {
      Get.put(OperationsAdminLoanDetailsController());
    }
    final OperationsAdminLoanDetailsController con = Get.find<OperationsAdminLoanDetailsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuotas / Detalles'),
        backgroundColor: Colors.indigo[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: con.loadDetails,
          ),
        ],
      ),
      body: Column(
        children: [
          _header(con),
          Expanded(child: _body(con)),
        ],
      ),
    );
  }

  Widget _header(OperationsAdminLoanDetailsController con) {
    final loan = con.loan;
    final clientName = loan?.client?.name ?? 'Cliente';
    final total = loan?.totalAmount ?? 0;

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              clientName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _pill('Total', con.formatMoney(total), Colors.blue),
                _pill('Pagos', con.formatMoney(con.payments), Colors.green),
                _pill('Saldo', con.formatMoney(con.balance), Colors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String label, String value, MaterialColor color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: TextStyle(color: color.shade800)),
          Text(value, style: TextStyle(color: color.shade800, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _body(OperationsAdminLoanDetailsController con) {
    return GetBuilder<OperationsAdminLoanDetailsController>(
      builder: (con) {
        if (con.loading.value && con.details.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (con.errorMessage.value.isNotEmpty) {
          return Center(child: Text(con.errorMessage.value));
        }
        if (con.details.isEmpty) {
          return Center(
            child: Text(
              'Este préstamo no tiene líneas de pago aún.\nGenera las líneas desde “Editar Préstamo”.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700]),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => con.loadDetails(),
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: con.details.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) => _detailTile(con, con.details[i]),
          ),
        );
      },
    );
  }

  Widget _detailTile(OperationsAdminLoanDetailsController con, LoanDetail d) {
    final money = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final pay = money.format(d.pay ?? 0);
    final real = money.format(d.realPay ?? 0);
    final paid = (d.realPay ?? 0) > 0;
    final day = _formatDate(d.payDay);
    final realDay = _formatDate(d.realPayDay);

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: paid ? Colors.green[100] : Colors.grey[200],
        child: Text('${d.line ?? '-'}', style: TextStyle(color: paid ? Colors.green[800] : Colors.grey[800])),
      ),
      title: Text('Pago: $pay'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Programado: $day'),
          Text('Pagado: $real${realDay != '-' ? ' ($realDay)' : ''}'),
          if ((d.daysLate ?? 0) > 0) Text('Atraso: ${d.daysLate} días', style: const TextStyle(color: Colors.red)),
        ],
      ),
      trailing: Wrap(
        spacing: 4,
        children: [
          IconButton(
            tooltip: paid ? 'Revertir pago' : 'Recibir pago',
            icon: Icon(paid ? Icons.undo : Icons.payments, color: paid ? Colors.orange : Colors.blue),
            onPressed: () async {
              if (paid) {
                final confirmed = await Get.dialog<bool>(
                  AlertDialog(
                    title: const Text('Revertir pago'),
                    content: const Text('¿Deseas revertir este pago?'),
                    actions: [
                      TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
                      TextButton(onPressed: () => Get.back(result: true), child: const Text('Revertir')),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await con.revertPayment(d);
                }
              } else {
                await _showReceiveDialog(con, d);
              }
            },
          ),
          IconButton(
            tooltip: 'Eliminar línea',
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => con.deleteDetail(d),
          ),
        ],
      ),
    );
  }

  Future<void> _showReceiveDialog(OperationsAdminLoanDetailsController con, LoanDetail d) async {
    final amountCtrl = TextEditingController(text: (d.pay ?? 0).toString());
    DateTime selected = DateTime.now();

    await Get.dialog(
      AlertDialog(
        title: const Text('Recibir pago'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Monto recibido (real_pay) *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Fecha de pago (real_pay_day)'),
                    subtitle: Text(DateFormat('yyyy-MM-dd').format(selected)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selected,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => selected = picked);
                      }
                    },
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              final raw = amountCtrl.text.trim().replaceAll(',', '.');
              final value = double.tryParse(raw);
              if (value == null || value <= 0) {
                Get.snackbar('Error', 'Monto inválido', backgroundColor: Colors.red, colorText: Colors.white);
                return;
              }
              Get.back();
              await con.receivePayment(detail: d, realPay: value, realPayDay: selected);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? s) {
    if (s == null || s.trim().isEmpty) return '-';
    try {
      final d = DateTime.parse(s);
      return DateFormat('yyyy-MM-dd').format(d);
    } catch (_) {
      return s.split(' ').first;
    }
  }
}

