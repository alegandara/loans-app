import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'operations_admin_loans_list_controller.dart';
import '../../../../../models/loan.dart';
import '../details/operations_admin_loan_details_page.dart';

class OperationsAdminLoansListPage extends StatelessWidget {
  final OperationsAdminLoansListController con = Get.find<OperationsAdminLoansListController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Column(
          children: [
          // Header con usuario, cobrador y contador
          Container(
            padding: const EdgeInsets.fromLTRB(12, 6, 8, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 2,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Préstamos',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                      icon: const Icon(Icons.filter_list, size: 22),
                      tooltip: 'Filtros',
                      onPressed: () => _showFiltersDialog(context, con),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                      icon: const Icon(Icons.refresh, size: 22),
                      tooltip: 'Refrescar',
                      onPressed: () => con.loadLoans(),
                    ),
                  ],
                ),
                GetBuilder<OperationsAdminLoansListController>(
                  builder: (c) {
                    final name = '${c.userName} ${c.userLastname}'.trim();
                    final mid = c.messengerId;
                    final money = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
                    final labelStyle = TextStyle(fontSize: 10, color: Colors.grey[700], height: 1.1);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mid != null && mid.isNotEmpty
                              ? '$name · Cob. $mid'
                              : name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Abiertos: ${c.openLoansCount}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green[700],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'Cerrados: ${c.closedLoansCount}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Monto asignado', style: labelStyle),
                                  Text(
                                    money.format(c.openLoansLoanAmountSum),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                      height: 1.15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Interés', style: labelStyle),
                                  Text(
                                    money.format(c.openLoansTaxAmountSum),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                      height: 1.15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          // Barra de búsqueda
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: GetBuilder<OperationsAdminLoansListController>(
                builder: (con) => TextField(
                  controller: con.searchController,
                  onChanged: (value) => con.searchQuery.value = value,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Cliente, DNI o ID préstamo',
                    hintStyle: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 36),
                    suffixIcon: con.searchQuery.value.isNotEmpty
                        ? IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: con.clearSearch,
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  ),
                ),
              ),
            ),
          // Lista de préstamos
            Expanded(
              child: _buildLoanList(),
            ),
          ],
        ),
    );
  }

  Widget _buildLoanList() {
    return GetBuilder<OperationsAdminLoansListController>(
      builder: (con) {
        if (con.loading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Cargando préstamos...'),
              ],
            ),
          );
        }

        if (con.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                const SizedBox(height: 16),
                Text(
                  con.errorMessage.value,
                  style: TextStyle(fontSize: 16, color: Colors.red[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => con.loadLoans(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (con.loans.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.account_balance, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No hay préstamos registrados',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        if (con.filteredLoans.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No se encontraron resultados',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Intenta con otros términos de búsqueda',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          itemCount: con.filteredLoans.length,
          separatorBuilder: (_, __) => const SizedBox(height: 2),
          padding: const EdgeInsets.only(bottom: 12, left: 10, right: 10),
          itemBuilder: (context, index) {
            final loan = con.filteredLoans[index];
            return _buildLoanCard(context, loan, con);
          },
        );
      },
    );
  }

  Widget _buildLoanCard(
    BuildContext context,
    Loan loan,
    OperationsAdminLoansListController con,
  ) {
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final vat = loan.client?.vat;
    final dateStr = loan.date != null ? _formatDate(loan.date!) : '';
    final meta = [
      if (dateStr.isNotEmpty) dateStr,
      if (vat != null && vat.isNotEmpty) 'DNI $vat',
    ].join(' · ');

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: () async {
          await Get.to(
            () => const OperationsAdminLoanDetailsPage(),
            arguments: loan,
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 4, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.indigo[100],
                child: Icon(Icons.account_balance, size: 18, color: Colors.indigo[700]),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      loan.client?.name ?? 'Cliente no disponible',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, height: 1.2),
                    ),
                    if (meta.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 10, color: Colors.grey[700], height: 1.1),
                        ),
                      ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'M ${currencyFormat.format(loan.loanAmount ?? 0)}',
                            style: TextStyle(color: Colors.green[700], fontSize: 11, fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'T ${currencyFormat.format(loan.totalAmount ?? 0)}',
                            style: TextStyle(color: Colors.blue[700], fontSize: 11, fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Pag ${currencyFormat.format(loan.payments ?? 0)}',
                            style: TextStyle(color: Colors.green[600], fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Sal ${currencyFormat.format(loan.balance ?? 0)}',
                            style: TextStyle(color: Colors.orange[800], fontSize: 11, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (loan.quotas != null || loan.quotasRestantes != null)
                      Text(
                        [
                          if (loan.quotas != null) 'Ctas ${loan.quotas}',
                          if (loan.quotasRestantes != null) 'Rest ${loan.quotasRestantes}',
                        ].join(' · '),
                        style: TextStyle(color: Colors.grey[600], fontSize: 10, height: 1.2),
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildStatusChip(loan.status),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    icon: const Icon(Icons.list_alt, color: Colors.green, size: 20),
                    tooltip: 'Ver cuotas',
                    onPressed: () async {
                      await Get.to(
                        () => const OperationsAdminLoanDetailsPage(),
                        arguments: loan,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String? status) {
    Color color;
    String text;
    
    switch (status?.toLowerCase()) {
      case 'open':
        color = Colors.green;
        text = 'A';
        break;
      case 'in process':
      case 'in_process':
        color = Colors.blue;
        text = 'P';
        break;
      case 'close':
      case 'closed':
        color = Colors.grey;
        text = 'C';
        break;
      case 'canceled':
      case 'cancelled':
        color = Colors.red;
        text = 'X';
        break;
      default:
        color = Colors.grey;
        text = status ?? 'N/A';
    }
    
    return Tooltip(
      message: _statusFullLabel(status),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  String _statusFullLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'open':
        return 'Abierto';
      case 'in process':
      case 'in_process':
        return 'En proceso';
      case 'close':
      case 'closed':
        return 'Cerrado';
      case 'canceled':
      case 'cancelled':
        return 'Cancelado';
      default:
        return status ?? 'Sin estado';
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd-MM-yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  String _formatDateDisplay(String? s) {
    if (s == null || s.trim().isEmpty) return '';
    try {
      final d = DateTime.parse(s.split(' ').first);
      return DateFormat('dd-MM-yyyy').format(d);
    } catch (_) {
      return s;
    }
  }

  void _showFiltersDialog(
    BuildContext context,
    OperationsAdminLoansListController con,
  ) {
    Get.dialog(
      AlertDialog(
        title: const Text('Filtros'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Filtro por cliente
              Obx(() => DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Cliente',
                  border: OutlineInputBorder(),
                ),
                value: con.filterClientId.value.isEmpty
                    ? null
                    : con.filterClientId.value,
                items: [
                  const DropdownMenuItem(value: '', child: Text('Todos')),
                  ...con.customers.map((customer) => DropdownMenuItem(
                        value: customer.id,
                        child: Text(customer.name ?? 'Sin nombre'),
                      )),
                ],
                onChanged: (value) {
                  con.filterClientId.value = value ?? '';
                },
              )),
              const SizedBox(height: 16),
              // Filtro por término
              Obx(() => DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Término',
                  border: OutlineInputBorder(),
                ),
                value: con.filterTermId.value.isEmpty
                    ? null
                    : con.filterTermId.value,
                items: [
                  const DropdownMenuItem(value: '', child: Text('Todos')),
                  ...con.terms.map((term) => DropdownMenuItem(
                        value: term.id.toString(),
                        child: Text(term.name ?? ''),
                      )),
                ],
                onChanged: (value) {
                  con.filterTermId.value = value ?? '';
                },
              )),
              const SizedBox(height: 16),
              // Filtro por impuesto
              Obx(() => DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Impuesto',
                  border: OutlineInputBorder(),
                ),
                value: con.filterTaxId.value.isEmpty ? null : con.filterTaxId.value,
                items: [
                  const DropdownMenuItem(value: '', child: Text('Todos')),
                  ...con.taxes.map((tax) => DropdownMenuItem(
                        value: tax.id.toString(),
                        child: Text('${tax.name ?? ''} (${tax.percentage ?? 0}%)'),
                      )),
                ],
                onChanged: (value) => con.filterTaxId.value = value ?? '',
              )),
              const SizedBox(height: 16),
              // Filtro por período
              Obx(() => DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Período',
                  border: OutlineInputBorder(),
                ),
                value: con.filterPeriodId.value.isEmpty ? null : con.filterPeriodId.value,
                items: [
                  const DropdownMenuItem(value: '', child: Text('Todos')),
                  ...con.periods.map((p) => DropdownMenuItem(
                        value: p.id.toString(),
                        child: Text('${p.name ?? ''} (${p.days ?? 0} días)'),
                      )),
                ],
                onChanged: (value) => con.filterPeriodId.value = value ?? '',
              )),
              const SizedBox(height: 16),
              // Filtro por grupo
              Obx(() => DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Grupo',
                  border: OutlineInputBorder(),
                ),
                value: con.filterGroupId.value.isEmpty ? null : con.filterGroupId.value,
                items: [
                  const DropdownMenuItem(value: '', child: Text('Todos')),
                  ...con.groups.map((g) => DropdownMenuItem(
                        value: g.id.toString(),
                        child: Text(g.name ?? ''),
                      )),
                ],
                onChanged: (value) => con.filterGroupId.value = value ?? '',
              )),
              const SizedBox(height: 16),
              // Filtro por estado
              Obx(() => DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Estado',
                  border: OutlineInputBorder(),
                ),
                value: con.filterStatus.value.isEmpty ? null : con.filterStatus.value,
                items: const [
                  DropdownMenuItem(value: '', child: Text('Todos')),
                  DropdownMenuItem(value: 'open', child: Text('Abierto')),
                  DropdownMenuItem(value: 'in process', child: Text('En proceso')),
                  DropdownMenuItem(value: 'close', child: Text('Cerrado')),
                  DropdownMenuItem(value: 'canceled', child: Text('Cancelado')),
                ],
                onChanged: (value) => con.filterStatus.value = value ?? '',
              )),
              const SizedBox(height: 16),
              // Filtro por fecha desde
              Obx(() => InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) {
                    con.filterDateFrom.value =
                        DateFormat('yyyy-MM-dd').format(date);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha desde',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    con.filterDateFrom.value.isEmpty
                        ? 'Seleccionar fecha'
                        : _formatDateDisplay(con.filterDateFrom.value),
                  ),
                ),
              )),
              const SizedBox(height: 16),
              // Filtro por fecha hasta
              Obx(() => InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) {
                    con.filterDateTo.value =
                        DateFormat('yyyy-MM-dd').format(date);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha hasta',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    con.filterDateTo.value.isEmpty
                        ? 'Seleccionar fecha'
                        : _formatDateDisplay(con.filterDateTo.value),
                  ),
                ),
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              con.clearFilters();
              Get.back();
            },
            child: const Text('Limpiar'),
          ),
          TextButton(
            onPressed: () {
              con.applyFilters();
              Get.back();
            },
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
  }
}
