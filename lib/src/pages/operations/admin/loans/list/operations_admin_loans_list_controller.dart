import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../../models/loan.dart';
import '../../../../../providers/loans_provider.dart';
import '../../../../../providers/customers_provider.dart';
import '../../../../../providers/terms_provider.dart';
import '../../../../../providers/taxes_provider.dart';
import '../../../../../providers/groups_provider.dart';
import '../../../../../providers/periods_provider.dart';
import '../../../../../models/customer.dart';
import '../../../../../models/terms.dart';
import '../../../../../models/tax.dart';
import '../../../../../models/group.dart';
import '../../../../../models/period.dart';

class OperationsAdminLoansListController extends GetxController {
  final LoansProvider loansProvider = LoansProvider();
  final CustomersProvider customersProvider = CustomersProvider();
  final TermsProvider termsProvider = TermsProvider();
  final TaxesProvider taxesProvider = TaxesProvider();
  final GroupsProvider groupsProvider = GroupsProvider();
  final PeriodsProvider periodsProvider = PeriodsProvider();

  RxList<Loan> loans = <Loan>[].obs;
  RxList<Loan> filteredLoans = <Loan>[].obs;
  RxInt totalLoans = 0.obs;
  RxList<Customer> customers = <Customer>[].obs;
  RxList<Terms> terms = <Terms>[].obs;
  RxList<Tax> taxes = <Tax>[].obs;
  RxList<Group> groups = <Group>[].obs;
  RxList<Period> periods = <Period>[].obs;

  RxBool loading = false.obs;
  RxString errorMessage = ''.obs;
  RxInt currentPage = 1.obs;
  RxInt totalPages = 1.obs;
  RxInt totalItems = 0.obs;

  // Búsqueda
  final searchController = TextEditingController();
  RxString searchQuery = ''.obs;

  // Filtros
  RxString filterClientId = ''.obs;
  RxString filterTermId = ''.obs;
  RxString filterTaxId = ''.obs;
  RxString filterGroupId = ''.obs;
  RxString filterPeriodId = ''.obs;
  RxString filterStatus = ''.obs;
  RxString filterDateFrom = ''.obs;
  RxString filterDateTo = ''.obs;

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
    ever(searchQuery, (_) => searchLoans(searchQuery.value));
    loadInitialData();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadInitialData() async {
    await Future.wait([
      loadCustomers(),
      loadTerms(),
      loadTaxes(),
      loadGroups(),
      loadPeriods(),
    ]);
    loadLoans();
  }

  Future<void> loadCustomers() async {
    try {
      final mid = messengerId;
      if (mid != null && mid.isNotEmpty) {
        final result = await customersProvider.getByMessengerId(mid);
        customers.assignAll(result.customers);
      } else {
        customers.assignAll(await customersProvider.getAll());
      }
    } catch (e) {
      print('Error al cargar clientes: $e');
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

  Future<void> loadTaxes() async {
    try {
      final result = await taxesProvider.getAll(null);
      taxes.assignAll(result);
    } catch (e) {
      print('Error al cargar impuestos: $e');
    }
  }

  Future<void> loadGroups() async {
    try {
      final result = await groupsProvider.getAll(null);
      groups.assignAll(result);
    } catch (e) {
      print('Error al cargar grupos: $e');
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
      // Filtros base (sin page/per_page)
      final baseParams = <String, dynamic>{};
      if (filterClientId.value.isNotEmpty) {
        baseParams['client_id'] = filterClientId.value;
      }
      if (filterTermId.value.isNotEmpty) {
        baseParams['term_id'] = filterTermId.value;
      }
      if (filterTaxId.value.isNotEmpty) {
        baseParams['tax_id'] = filterTaxId.value;
      }
      if (filterGroupId.value.isNotEmpty) {
        baseParams['group_id'] = filterGroupId.value;
      }
      if (filterPeriodId.value.isNotEmpty) {
        baseParams['period_id'] = filterPeriodId.value;
      }
      if (filterStatus.value.isNotEmpty) {
        baseParams['status'] = filterStatus.value;
      }
      if (filterDateFrom.value.isNotEmpty) {
        baseParams['date_from'] = filterDateFrom.value;
      }
      if (filterDateTo.value.isNotEmpty) {
        baseParams['date_to'] = filterDateTo.value;
      }

      // Todas las páginas se concatenan dentro de [LoansProvider.getByMessengerId]
      final result = await loansProvider.getByMessengerId(mid, params: baseParams);
      final allLoans = result.loans;
      final totalFromApi = result.total;

      loans.assignAll(allLoans);
      filteredLoans.assignAll(allLoans);
      totalLoans.value = totalFromApi > 0 ? totalFromApi : allLoans.length;
      loans.refresh();
      filteredLoans.refresh();
      update();

      await loadStatistics();
    } catch (e) {
      print('Error en loadLoans: $e');
      errorMessage.value = 'Error al cargar préstamos: $e';
      loans.clear();
      filteredLoans.clear();
      totalLoans.value = 0;
    } finally {
      loading.value = false;
      update(); // GetBuilder no escucha .obs; forzar rebuild al terminar
    }
  }

  Future<void> loadStatistics() async {
    try {
      // Preferir endpoint si existe
      final stats = await loansProvider.getLoansStatistics({
        if (messengerId != null && messengerId!.isNotEmpty) 'messenger_id': messengerId!,
        if (filterClientId.value.isNotEmpty) 'client_id': filterClientId.value,
        if (filterDateFrom.value.isNotEmpty) 'date_from': filterDateFrom.value,
        if (filterDateTo.value.isNotEmpty) 'date_to': filterDateTo.value,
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

    // Fallback: calcular en frontend sobre lista cargada, excluyendo status close/closed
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

  void searchLoans(String query) {
    if (query.isEmpty) {
      filteredLoans.assignAll(loans);
    } else {
      final searchLower = query.toLowerCase();
      filteredLoans.assignAll(
        loans.where((loan) {
          final clientName = loan.client?.name?.toLowerCase() ?? '';
          final clientVat = loan.client?.vat?.toLowerCase() ?? '';
          final loanId = loan.id?.toString() ?? '';
          return clientName.contains(searchLower) ||
              clientVat.contains(searchLower) ||
              loanId.contains(searchLower);
        }).toList()
      );
    }
    filteredLoans.refresh();
    update();
  }

  void clearSearch() {
    searchQuery.value = '';
    searchController.clear();
    filteredLoans.assignAll(loans);
    filteredLoans.refresh();
    update();
  }

  void clearFilters() {
    filterClientId.value = '';
    filterTermId.value = '';
    filterTaxId.value = '';
    filterGroupId.value = '';
    filterPeriodId.value = '';
    filterStatus.value = '';
    filterDateFrom.value = '';
    filterDateTo.value = '';
    clearSearch();
    currentPage.value = 1;
    loadLoans();
  }

  void applyFilters() {
    currentPage.value = 1;
    loadLoans();
  }

  void changePage(int page) {
    currentPage.value = page;
    loadLoans();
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
