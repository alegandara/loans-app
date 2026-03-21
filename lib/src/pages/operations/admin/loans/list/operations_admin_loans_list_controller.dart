import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../../models/loan.dart';
import '../../../../../providers/loans_provider.dart';

class OperationsAdminLoansListController extends GetxController {
  final LoansProvider loansProvider = LoansProvider();

  RxList<Loan> loans = <Loan>[].obs;
  RxList<Loan> filteredLoans = <Loan>[].obs;
  RxInt totalLoans = 0.obs;

  RxBool loading = false.obs;
  RxString errorMessage = ''.obs;

  // Búsqueda
  final searchController = TextEditingController();
  RxString searchQuery = ''.obs;

  // Filtros: solo estado (API) y tope de cuotas restantes (local, ≤ N)
  RxString filterStatus = ''.obs;
  RxString filterQuotasRestantesMax = ''.obs;

  String? get messengerId => GetStorage().read('_messenger_id')?.toString();
  String get userName => GetStorage().read('_user_name') ?? 'Usuario';
  String get userLastname => GetStorage().read('_user_lastname') ?? '';

  static bool isLoanClosed(Loan l) {
    final s = (l.status ?? '').toLowerCase().trim();
    return s == 'close' || s == 'closed';
  }

  /// Conteos y sumas sobre la lista cargada (todos los créditos del cobrador).
  int get openLoansCount => loans.where((l) => !isLoanClosed(l)).length;
  int get closedLoansCount => loans.where((l) => isLoanClosed(l)).length;

  /// Suma de `loan_amount` solo en créditos abiertos (no cerrados).
  double get openLoansLoanAmountSum {
    double sum = 0;
    for (final l in loans) {
      if (!isLoanClosed(l)) sum += (l.loanAmount ?? 0);
    }
    return double.parse(sum.toStringAsFixed(2));
  }

  /// Suma de `tax_amount` solo en créditos abiertos.
  double get openLoansTaxAmountSum {
    double sum = 0;
    for (final l in loans) {
      if (!isLoanClosed(l)) sum += (l.taxAmount ?? 0);
    }
    return double.parse(sum.toStringAsFixed(2));
  }

  // Estadísticas (excluye préstamos cerrados)
  RxInt statsTotalLoans = 0.obs;
  RxDouble statsLoanAmount = 0.0.obs;
  RxDouble statsTaxAmount = 0.0.obs;
  RxDouble statsTotalAmount = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    ever(searchQuery, (_) => syncFilteredLoans());
    loadLoans();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// Normaliza `status` del API (espacios, guiones bajos).
  static String _normalizedLoanStatus(Loan l) {
    var s = (l.status ?? '').toLowerCase().trim().replaceAll('_', ' ');
    s = s.replaceAll(RegExp(r'\s+'), ' ');
    return s;
  }

  /// Compara estado del préstamo con el valor del filtro (incluye alias típicos del API).
  static bool loanMatchesStatusFilter(Loan l, String filterValue) {
    final s = _normalizedLoanStatus(l);
    final f = filterValue.toLowerCase().trim();
    if (f.isEmpty) return true;
    switch (f) {
      case 'open':
        // "Abierto" = créditos activos: no cerrados ni cancelados (incluye `in process`, etc.)
        if (s.isEmpty) return true;
        if (s == 'close' || s == 'closed') return false;
        if (s == 'canceled' || s == 'cancelled') return false;
        return true;
      case 'close':
        return s == 'close' || s == 'closed';
      case 'in process':
        return s == 'in process';
      case 'canceled':
        return s == 'canceled' || s == 'cancelled';
      default:
        return s == f.replaceAll('_', ' ').replaceAll(RegExp(r'\s+'), ' ');
    }
  }

  /// Filtro por estado (cliente), cuotas restantes (≤ N) y búsqueda sobre [loans].
  void syncFilteredLoans() {
    Iterable<Loan> list = loans;

    final statusFilter = filterStatus.value.trim();
    if (statusFilter.isNotEmpty) {
      list = list.where((l) => loanMatchesStatusFilter(l, statusFilter));
    }

    // Cuotas restantes: solo si el usuario escribió un número entero válido (vacío = sin filtro)
    final cap = filterQuotasRestantesMax.value.trim();
    if (cap.isNotEmpty) {
      final n = int.tryParse(cap);
      if (n != null && n >= 0) {
        list = list.where((l) {
          final qr = l.quotasRestantes;
          if (qr == null) return false;
          return qr <= n;
        });
      }
    }

    final query = searchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((loan) {
        final clientName = loan.client?.name?.toLowerCase() ?? '';
        final clientVat = loan.client?.vat?.toLowerCase() ?? '';
        final loanId = loan.id?.toString() ?? '';
        return clientName.contains(query) ||
            clientVat.contains(query) ||
            loanId.contains(query);
      });
    }

    filteredLoans.assignAll(list.toList());
    filteredLoans.refresh();
    update();
  }

  void loadLoans() async {
    loading.value = true;
    errorMessage.value = '';
    update();

    final mid = messengerId;
    if (mid == null || mid.isEmpty) {
      errorMessage.value = 'No hay cobrador asignado. Inicia sesión nuevamente.';
      loans.clear();
      filteredLoans.clear();
      totalLoans.value = 0;
      loading.value = false;
      update();
      return;
    }

    try {
      // Sin filtro en API: muchos backends no aplican `status` en by-messenger;
      // filtramos estado en [syncFilteredLoans] para que siempre coincida con la UI.
      final result = await loansProvider.getByMessengerId(mid);
      final allLoans = result.loans;
      final totalFromApi = result.total;

      loans.assignAll(allLoans);
      totalLoans.value = totalFromApi > 0 ? totalFromApi : allLoans.length;
      loans.refresh();

      syncFilteredLoans();

      await loadStatistics();
    } catch (e) {
      print('Error en loadLoans: $e');
      errorMessage.value = 'Error al cargar préstamos: $e';
      loans.clear();
      filteredLoans.clear();
      totalLoans.value = 0;
    } finally {
      loading.value = false;
      update();
    }
  }

  Future<void> loadStatistics() async {
    try {
      final stats = await loansProvider.getLoansStatistics({
        if (messengerId != null && messengerId!.isNotEmpty) 'messenger_id': messengerId!,
      });

      if (stats != null) {
        statsTotalLoans.value = (stats['total_loans'] is num)
            ? (stats['total_loans'] as num).toInt()
            : int.tryParse('${stats['total_loans'] ?? 0}') ?? 0;
        statsLoanAmount.value = double.tryParse('${stats['total_loan_amount'] ?? 0}'.replaceAll(',', '.')) ?? 0;
        statsTaxAmount.value = double.tryParse('${stats['total_tax_amount'] ?? 0}'.replaceAll(',', '.')) ?? 0;
        statsTotalAmount.value = double.tryParse('${stats['total_amount'] ?? 0}'.replaceAll(',', '.')) ?? 0;
        return;
      }
    } catch (_) {
      // fallback abajo
    }

    final openLike = loans.where((l) {
      final s = (l.status ?? '').toLowerCase();
      return s != 'close' && s != 'closed';
    }).toList();

    double sumLoan = 0;
    double sumTax = 0;
    double sumTotal = 0;
    for (final l in openLike) {
      sumLoan += (l.loanAmount ?? 0);
      sumTax += (l.taxAmount ?? 0);
      sumTotal += (l.totalAmount ?? 0);
    }
    statsTotalLoans.value = openLike.length;
    statsLoanAmount.value = double.parse(sumLoan.toStringAsFixed(2));
    statsTaxAmount.value = double.parse(sumTax.toStringAsFixed(2));
    statsTotalAmount.value = double.parse(sumTotal.toStringAsFixed(2));
  }

  void clearSearch() {
    searchQuery.value = '';
    searchController.clear();
    syncFilteredLoans();
  }

  void clearFilters() {
    filterStatus.value = '';
    filterQuotasRestantesMax.value = '';
    clearSearch();
    loadLoans();
  }

  void applyFilters() {
    syncFilteredLoans();
    update();
  }

  Future<void> deleteLoan(int loanId) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar este préstamo?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      loading.value = true;

      try {
        final response = await loansProvider.deleteLoan(loanId);

        if (response.success == true) {
          Get.snackbar(
            '✅ Préstamo Eliminado',
            'El préstamo ha sido eliminado correctamente',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
            snackPosition: SnackPosition.TOP,
            margin: const EdgeInsets.all(10),
            borderRadius: 10,
          );
          loadLoans();
        } else {
          Get.snackbar(
            '❌ Error al Eliminar',
            response.message ?? 'No se pudo eliminar el préstamo',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
            snackPosition: SnackPosition.TOP,
            margin: const EdgeInsets.all(10),
            borderRadius: 10,
          );
        }
      } catch (e) {
        Get.snackbar(
          '❌ Error Inesperado',
          'Ocurrió un problema al eliminar el préstamo: $e',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
          snackPosition: SnackPosition.TOP,
          margin: const EdgeInsets.all(10),
          borderRadius: 10,
        );
      } finally {
        loading.value = false;
      }
    }
  }
}
