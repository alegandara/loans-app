import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../models/loan_detail.dart';
import '../../../../../providers/config_provider.dart';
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
          GetBuilder<OperationsAdminLoanDetailsController>(
            builder: (c) => _header(c),
          ),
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

  Color? _statusBackgroundColor(String? status) {
    if (status == null || status.trim().isEmpty) return null;
    final s = status.trim().toLowerCase();
    if (s == 'accept' || s == 'accepted') return Colors.green.shade50;
    if (s == 'pending') return Colors.yellow.shade50;
    return null;
  }

  bool _isStatusPending(String? status) {
    if (status == null || status.trim().isEmpty) return false;
    return status.trim().toLowerCase() == 'pending';
  }

  Widget _detailTile(OperationsAdminLoanDetailsController con, LoanDetail d) {
    final money = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final pay = money.format(d.pay ?? 0);
    final real = money.format(d.realPay ?? 0);
    final paid = (d.realPay ?? 0) > 0;
    final day = _formatDate(d.payDay);
    final realDay = _formatDate(d.realPayDay);
    final hasProofImage = (d.imagePay != null && d.imagePay!.isNotEmpty) ||
        (d.imagePayUrl != null && d.imagePayUrl!.isNotEmpty);
    final bgColor = _statusBackgroundColor(d.status);
    final canRevert = paid && _isStatusPending(d.status);

    return Container(
      color: bgColor,
      child: ListTile(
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
            if (hasProofImage)
              IconButton(
                tooltip: 'Ver comprobante',
                icon: const Icon(Icons.image, color: Colors.teal),
                onPressed: () => _showImageDialog(con, d),
              ),
            IconButton(
              tooltip: paid
                  ? (canRevert ? 'Revertir pago' : 'Pago aceptado, no se puede revertir')
                  : 'Recibir pago',
              icon: Icon(
                paid ? Icons.undo : Icons.payments,
                color: paid ? (canRevert ? Colors.orange : Colors.grey) : Colors.blue,
              ),
              onPressed: canRevert || !paid
                  ? () async {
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
              }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showReceiveDialog(OperationsAdminLoanDetailsController con, LoanDetail d) async {
    final amountCtrl = TextEditingController(text: (d.pay ?? 0).toString());
    DateTime selected = DateTime.now();
    File? imageFile;

    await Get.dialog(
      AlertDialog(
        title: Text('Recibir pago - Línea ${d.line ?? ''}'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      title: const Text('Fecha de pago (real_pay_day) *'),
                      subtitle: Text(DateFormat('dd-MM-yyyy').format(selected)),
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
                    const SizedBox(height: 12),
                    const Text('Comprobante de pago (opcional)', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final source = await Get.bottomSheet<ImageSource>(
                          SafeArea(
                            child: Wrap(
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.camera_alt),
                                  title: const Text('Tomar foto'),
                                  onTap: () => Get.back(result: ImageSource.camera),
                                ),
                                ListTile(
                                  leading: const Icon(Icons.photo_library),
                                  title: const Text('Galería'),
                                  onTap: () => Get.back(result: ImageSource.gallery),
                                ),
                              ],
                            ),
                          ),
                        );
                        if (source != null) {
                          final picker = ImagePicker();
                          final x = await picker.pickImage(
                            source: source,
                            maxWidth: 1920,
                            maxHeight: 1920,
                            imageQuality: 85,
                          );
                          if (x != null) {
                            setState(() => imageFile = File(x.path));
                          }
                        }
                      },
                      icon: Icon(imageFile != null ? Icons.check_circle : Icons.add_photo_alternate),
                      label: Text(imageFile != null ? 'Imagen seleccionada' : 'Subir imagen'),
                    ),
                  ],
                ),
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
              await con.receivePayment(
                detail: d,
                realPay: value,
                realPayDay: selected,
                imagePayFile: imageFile,
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showImageDialog(OperationsAdminLoanDetailsController con, LoanDetail d) {
    String? url = d.imagePayUrl;
    if ((url == null || url.isEmpty) && d.imagePay != null && d.imagePay!.isNotEmpty) {
      final config = Get.find<ConfigProvider>();
      final base = config.storageBaseUrl;
      if (base.isNotEmpty) {
        final path = d.imagePay!.startsWith('/') ? d.imagePay!.substring(1) : d.imagePay!;
        url = path.startsWith('storage/') ? '$base/$path' : '$base/storage/$path';
      }
    }
    if (url == null || url.isEmpty) {
      Get.snackbar('Sin imagen', 'No hay comprobante disponible', backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }
    Get.dialog(
      Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: const Text('Comprobante de pago'),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            InteractiveViewer(
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 64),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? s) {
    if (s == null || s.trim().isEmpty) return '-';
    try {
      final d = DateTime.parse(s.split(' ').first);
      return DateFormat('dd-MM-yyyy').format(d);
    } catch (_) {
      return s.split(' ').first;
    }
  }
}

