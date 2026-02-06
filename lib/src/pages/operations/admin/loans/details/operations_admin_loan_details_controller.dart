import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../models/loan.dart';
import '../../../../../models/loan_detail.dart';
import '../../../../../models/response_api.dart';
import '../../../../../providers/loans_provider.dart';

class OperationsAdminLoanDetailsController extends GetxController {
  final LoansProvider loansProvider = LoansProvider();

  Loan? loan;
  final RxList<LoanDetail> details = <LoanDetail>[].obs;
  final RxBool loading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Loan) {
      loan = args;
    }
    if (args is Map && args['loan'] is Loan) {
      loan = args['loan'] as Loan;
    }
    loadDetails();
  }

  double get payments {
    double sum = 0;
    for (final d in details) {
      sum += (d.realPay ?? 0);
    }
    return double.parse(sum.toStringAsFixed(2));
  }

  double get balance {
    final total = loan?.totalAmount ?? 0;
    final bal = total - payments;
    return double.parse(bal.toStringAsFixed(2));
  }

  Future<void> loadDetails() async {
    final loanId = loan?.id;
    if (loanId == null) {
      errorMessage.value = 'Préstamo no encontrado';
      return;
    }

    loading.value = true;
    errorMessage.value = '';
    try {
      final result = await loansProvider.getLoanDetailsByLoan(loanId);
      result.sort((a, b) => (a.line ?? 0).compareTo(b.line ?? 0));
      details.assignAll(result);
      details.refresh();
      update();
    } catch (e) {
      errorMessage.value = 'Error al cargar cuotas: $e';
      details.clear();
    } finally {
      loading.value = false;
    }
  }

  String formatMoney(double v) => NumberFormat.currency(symbol: '\$', decimalDigits: 2).format(v);

  Future<void> receivePayment({
    required LoanDetail detail,
    required double realPay,
    required DateTime realPayDay,
    double? grossPayment,
    DateTime? refPayDay,
  }) async {
    if (loan?.id == null || detail.id == null) return;

    final payDay = _parseDateOnly(detail.payDay);
    final realDay = DateTime(realPayDay.year, realPayDay.month, realPayDay.day);
    final late = payDay == null ? 0 : _daysDiff(payDay, realDay);
    final daysLate = late > 0 ? late : 0;

    final currentAmountToPay = detail.amountToPay ?? 0;
    final newAmountToPay = (currentAmountToPay - realPay);
    final amountToPay = newAmountToPay > 0 ? newAmountToPay : 0;

    final interest = detail.interest ?? (loan?.tax?.percentage ?? 0);
    final earnings = double.parse((realPay * (interest / 100)).toStringAsFixed(2));

    final updated = LoanDetail(
      loanId: detail.loanId,
      line: detail.line,
      payDay: detail.payDay,
      pay: detail.pay,
      amountToPay: double.parse(amountToPay.toStringAsFixed(2)),
      realPay: double.parse(realPay.toStringAsFixed(2)),
      realPayDay: _formatDateTime(realDay),
      daysLate: daysLate,
      interest: interest,
      earnings: earnings,
      grossPayment: grossPayment,
      // ref_pay_day no existe en el modelo actual; se envía por notes si el backend lo requiere.
      notes: detail.notes,
    );

    loading.value = true;
    try {
      final ResponseApi res = await loansProvider.updateLoanDetail(detail.id!, updated);
      if (res.success != true) {
        throw Exception(res.message ?? 'No se pudo registrar el pago');
      }

      await loadDetails();
      // Actualizar totales del préstamo
      final updLoan = await loansProvider.updateLoanFields(loan!.id!, {
        'payments': payments,
        'balance': balance,
      });
      if (updLoan.success != true) {
        // No bloquear UI; solo informar
        Get.snackbar(
          '⚠️ Aviso',
          updLoan.message ?? 'Pago registrado, pero no se pudo actualizar el saldo del préstamo',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        // Mantener valores en memoria (para header)
        loan!.payments = payments;
        loan!.balance = balance;
      }
    } finally {
      loading.value = false;
    }
  }

  Future<void> revertPayment(LoanDetail detail) async {
    if (loan?.id == null || detail.id == null) return;

    loading.value = true;
    try {
      final updated = LoanDetail(
        loanId: detail.loanId,
        line: detail.line,
        payDay: detail.payDay,
        pay: detail.pay,
        amountToPay: detail.amountToPay,
        realPay: 0,
        realPayDay: null,
        daysLate: 0,
        interest: detail.interest,
        earnings: 0,
        grossPayment: 0,
        notes: detail.notes,
      );

      final res = await loansProvider.updateLoanDetail(detail.id!, updated);
      if (res.success != true) {
        throw Exception(res.message ?? 'No se pudo revertir el pago');
      }

      await loadDetails();
      final updLoan = await loansProvider.updateLoanFields(loan!.id!, {
        'payments': payments,
        'balance': balance,
      });
      if (updLoan.success == true) {
        loan!.payments = payments;
        loan!.balance = balance;
      }
    } finally {
      loading.value = false;
    }
  }

  Future<void> deleteDetail(LoanDetail detail) async {
    if (detail.id == null) return;

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Deseas eliminar esta línea de pago?'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmed != true) return;

    loading.value = true;
    try {
      final res = await loansProvider.deleteLoanDetail(detail.id!);
      if (res.success != true) {
        throw Exception(res.message ?? 'No se pudo eliminar la línea');
      }
      await loadDetails();
      await loansProvider.updateLoanFields(loan!.id!, {
        'payments': payments,
        'balance': balance,
      });
    } finally {
      loading.value = false;
    }
  }

  DateTime? _parseDateOnly(String? s) {
    if (s == null || s.trim().isEmpty) return null;
    try {
      final d = DateTime.parse(s);
      return DateTime(d.year, d.month, d.day);
    } catch (_) {
      try {
        final only = s.split(' ').first;
        final d = DateTime.parse(only);
        return DateTime(d.year, d.month, d.day);
      } catch (_) {
        return null;
      }
    }
  }

  int _daysDiff(DateTime from, DateTime to) {
    final a = DateTime(from.year, from.month, from.day);
    final b = DateTime(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  String _formatDateTime(DateTime d) => DateFormat('yyyy-MM-dd 00:00:00').format(d);
}

