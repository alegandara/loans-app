import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../../models/loan.dart';
import '../../../../../models/customer.dart';
import '../../../../../models/tax.dart';
import '../../../../../models/period.dart';
import '../../../../../models/terms.dart';
import '../../../../../providers/loans_provider.dart';
import '../../../../../providers/customers_provider.dart';
import '../../../../../providers/taxes_provider.dart';
import '../../../../../providers/periods_provider.dart';
import '../../../../../providers/terms_provider.dart';
import '../../../../../models/loan_detail.dart';
import 'package:intl/intl.dart';
import '../../../../../utils/date_format.dart';

class OperationsAdminLoansCreateController extends GetxController {
  final LoansProvider loansProvider = LoansProvider();
  final CustomersProvider customersProvider = CustomersProvider();
  final TaxesProvider taxesProvider = TaxesProvider();
  final PeriodsProvider periodsProvider = PeriodsProvider();
  final TermsProvider termsProvider = TermsProvider();

  // Text controllers
  final TextEditingController clientController = TextEditingController();
  final TextEditingController loanAmountController = TextEditingController();
  final TextEditingController quotasController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  // Lists
  RxList<Customer> customers = <Customer>[].obs;
  RxList<Tax> taxes = <Tax>[].obs;
  RxList<Period> periods = <Period>[].obs;
  RxList<Terms> terms = <Terms>[].obs;

  // Selected values
  RxString selectedClientId = ''.obs;
  RxString selectedTaxId = ''.obs;
  RxString selectedPeriodId = ''.obs;
  RxString selectedTermId = ''.obs;

  // Calculated values
  RxDouble taxAmount = 0.0.obs;
  RxDouble totalAmount = 0.0.obs;
  RxDouble payAmount = 0.0.obs;
  RxDouble profilAmount = 0.0.obs;

  RxBool loading = false.obs;
  Loan? editingLoan;

  @override
  void onInit() {
    super.onInit();
    _initializeDate();
    loadInitialData();
    
    // Si viene un préstamo para editar
    if (Get.arguments != null && Get.arguments is Loan) {
      editingLoan = Get.arguments as Loan;
      _loadLoanData();
    }
  }

  void _initializeDate() {
    dateController.text = DateFormat('dd-MM-yyyy').format(DateTime.now());
  }

  void _loadLoanData() {
    if (editingLoan == null) return;

    selectedClientId.value = editingLoan!.clientId?.toString() ?? '';
    selectedTaxId.value = editingLoan!.taxId?.toString() ?? '';
    selectedPeriodId.value = editingLoan!.periodId?.toString() ?? '';
    selectedTermId.value = editingLoan!.termId?.toString() ?? '';
    
    loanAmountController.text = editingLoan!.loanAmount?.toString() ?? '';
    quotasController.text = editingLoan!.quotas?.toString() ?? '';
    dateController.text = editingLoan!.date != null && editingLoan!.date!.isNotEmpty
        ? _formatDateDisplay(editingLoan!.date!)
        : dateController.text;

    _calculateAmounts();
  }

  Future<void> loadInitialData() async {
    loading.value = true;
    try {
      await Future.wait([
        loadCustomers(),
        loadTaxes(),
        loadPeriods(),
        loadTerms(),
      ]);
    } finally {
      loading.value = false;
    }
  }

  Future<void> loadCustomers() async {
    try {
      final result = await customersProvider.getAll();
      customers.assignAll(result);
    } catch (e) {
      print('Error al cargar clientes: $e');
    }
  }

  Future<void> loadTaxes() async {
    try {
      final result = await taxesProvider.getAll(null);
      taxes.assignAll(result);
    } catch (e) {
      print('Error al cargar impuestos: $e');
    }
  }

  Future<void> loadPeriods() async {
    try {
      final result = await periodsProvider.getAll(null);
      periods.assignAll(result);
    } catch (e) {
      print('Error al cargar períodos: $e');
    }
  }

  Future<void> loadTerms() async {
    try {
      final result = await termsProvider.getAll();
      terms.assignAll(result);
    } catch (e) {
      print('Error al cargar términos: $e');
    }
  }

  void _calculateAmounts() {
    final loanAmount = double.tryParse(loanAmountController.text) ?? 0.0;
    final quotas = int.tryParse(quotasController.text) ?? 1;

    if (loanAmount <= 0 || quotas <= 0) {
      taxAmount.value = 0.0;
      totalAmount.value = 0.0;
      payAmount.value = 0.0;
      profilAmount.value = 0.0;
      return;
    }

    // Obtener el impuesto seleccionado
    final selectedTax = taxes.firstWhereOrNull((t) => t.id.toString() == selectedTaxId.value);
    final taxPercentage = selectedTax?.percentage ?? 0.0;

    // Calcular montos
    profilAmount.value = loanAmount * (taxPercentage / 100);
    totalAmount.value = loanAmount + profilAmount.value;
    payAmount.value = totalAmount.value / quotas;
    taxAmount.value = profilAmount.value;
  }

  void onLoanAmountChanged() {
    _calculateAmounts();
  }

  void onQuotasChanged() {
    _calculateAmounts();
  }

  void onTaxChanged(String? taxId) {
    selectedTaxId.value = taxId ?? '';
    _calculateAmounts();
  }

  Future<void> saveLoan() async {
    // Validaciones
    if (selectedClientId.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Debes seleccionar un cliente',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final loanAmount = double.tryParse(loanAmountController.text);
    if (loanAmount == null || loanAmount <= 0) {
      Get.snackbar(
        'Error',
        'El monto del préstamo debe ser mayor a 0',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final quotas = int.tryParse(quotasController.text);
    if (quotas == null || quotas < 1) {
      Get.snackbar(
        'Error',
        'El número de cuotas debe ser mayor a 0',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (selectedTaxId.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Debes seleccionar un impuesto',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (selectedPeriodId.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Debes seleccionar un período',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    loading.value = true;

    try {
      final selectedClient = customers.firstWhereOrNull((c) => c.id == selectedClientId.value);
      final groupId = selectedClient?.groupId;

      final loan = Loan(
        clientId: int.parse(selectedClientId.value),
        taxId: int.parse(selectedTaxId.value),
        periodId: int.parse(selectedPeriodId.value),
        termId: selectedTermId.value.isNotEmpty ? int.parse(selectedTermId.value) : null,
        groupId: groupId,
        quotas: quotas,
        date: toApiDate(dateController.text),
        loanAmount: loanAmount,
        taxAmount: taxAmount.value,
        totalAmount: totalAmount.value,
        payAmount: payAmount.value,
        profilAmount: profilAmount.value,
        payments: editingLoan?.payments ?? 0,
        balance: editingLoan?.balance ?? totalAmount.value,
        status: editingLoan?.status,
      );

      if (editingLoan != null) {
        loan.id = editingLoan!.id;
        final response = await loansProvider.updateLoan(loan.id!, loan);
        
        if (response.success == true) {
          Get.snackbar(
            '✅ Préstamo Actualizado',
            'El préstamo ha sido actualizado correctamente',
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          Get.back(result: true);
        } else {
          Get.snackbar(
            '❌ Error',
            response.message ?? 'No se pudo actualizar el préstamo',
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } else {
        final response = await loansProvider.createLoan(loan);
        
        if (response.success == true) {
          Get.snackbar(
            '✅ Préstamo Creado',
            'El préstamo ha sido creado correctamente',
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          Get.back(result: true);
        } else {
          Get.snackbar(
            '❌ Error',
            response.message ?? 'No se pudo crear el préstamo',
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        '❌ Error Inesperado',
        'Ocurrió un problema: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      loading.value = false;
    }
  }

  /// Genera líneas de pago (loans_details) según `CRUD-PRESTAMOS.ms`.
  Future<void> generatePaymentLines() async {
    if (editingLoan?.id == null) {
      Get.snackbar(
        'Error',
        'Guarda el préstamo antes de generar líneas',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final loanId = editingLoan!.id!;
    final quotas = int.tryParse(quotasController.text.trim()) ?? 0;
    if (quotas < 1) {
      Get.snackbar('Error', 'Cuotas inválidas', backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    final periodId = int.tryParse(selectedPeriodId.value);
    final taxId = int.tryParse(selectedTaxId.value);
    if (periodId == null || taxId == null) {
      Get.snackbar('Error', 'Selecciona impuesto y período', backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    final period = periods.firstWhereOrNull((p) => p.id == periodId);
    final tax = taxes.firstWhereOrNull((t) => t.id == taxId);
    final periodDays = period?.days ?? 0;
    final interest = tax?.percentage ?? 0.0;
    if (periodDays < 1) {
      Get.snackbar('Error', 'Período inválido', backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    final base = _parseDate(dateController.text.trim());
    if (base == null) {
      Get.snackbar('Error', 'Fecha inválida', backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    loading.value = true;
    try {
      final existing = await loansProvider.getLoanDetailsByLoan(loanId);
      if (existing.isNotEmpty) {
        Get.snackbar('Información', 'Este préstamo ya tiene líneas generadas', backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }

      final totalAmountValue = totalAmount.value;
      final rawPayAmount = payAmount.value;
      double totalScheduled = 0;

      for (int i = 0; i < quotas; i++) {
        DateTime due = DateTime(base.year, base.month, base.day, 12, 0, 0).add(Duration(days: (i + 1) * periodDays));
        if (periodId == 1) {
          while (due.weekday == DateTime.sunday) {
            due = due.add(const Duration(days: 1));
          }
        }

        final isLast = (i == quotas - 1);
        final remaining = double.parse((totalAmountValue - totalScheduled).toStringAsFixed(2));

        final double payLine = isLast ? remaining : rawPayAmount.ceilToDouble();
        totalScheduled = double.parse((totalScheduled + payLine).toStringAsFixed(2));

        final earnings = double.parse((payLine * (interest / 100)).toStringAsFixed(2));

        final detail = LoanDetail(
          loanId: loanId,
          line: i + 1,
          payDay: DateFormat('yyyy-MM-dd 00:00:00').format(DateTime(due.year, due.month, due.day)),
          amountToPay: 0,
          pay: payLine,
          realPay: 0,
          realPayDay: null,
          daysLate: 0,
          interest: interest,
          earnings: earnings,
          notes: null,
          imagePay: null,
        );

        final res = await loansProvider.createLoanDetail(detail);
        if (res.success != true) {
          throw Exception(res.message ?? 'Error al crear línea ${i + 1}');
        }
      }

      final upd = await loansProvider.updateLoanFields(loanId, {'status': 'in process'});
      if (upd.success == true) {
        editingLoan!.status = 'in process';
      }

      Get.snackbar('✅ Listo', 'Líneas de pago generadas', backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('❌ Error', e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      loading.value = false;
    }
  }

  Future<void> closeLoanIfPaid() async {
    if (editingLoan?.id == null) return;

    final total = editingLoan?.totalAmount ?? totalAmount.value;
    final paymentsValue = editingLoan?.payments ?? 0;
    if (paymentsValue + 0.0001 < total) {
      Get.snackbar(
        'No se puede cerrar',
        'El préstamo no está completamente pagado (pagos < total).',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Cerrar préstamo'),
        content: const Text('¿Marcar este préstamo como cerrado?'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Cerrar')),
        ],
      ),
    );
    if (confirmed != true) return;

    loading.value = true;
    try {
      final res = await loansProvider.updateLoanFields(editingLoan!.id!, {'status': 'close'});
      if (res.success == true) {
        editingLoan!.status = 'close';
        Get.snackbar('✅ Cerrado', 'Préstamo cerrado correctamente', backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        Get.snackbar('❌ Error', res.message ?? 'No se pudo cerrar', backgroundColor: Colors.red, colorText: Colors.white);
      }
    } finally {
      loading.value = false;
    }
  }

  DateTime? _parseDate(String s) => parseDate(s);

  String _formatDateDisplay(String s) {
    final d = parseDate(s);
    return d != null ? DateFormat('dd-MM-yyyy').format(d) : s;
  }

  @override
  void onClose() {
    clientController.dispose();
    loanAmountController.dispose();
    quotasController.dispose();
    dateController.dispose();
    super.onClose();
  }
}
