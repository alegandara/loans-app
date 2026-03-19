import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'operations_admin_loans_list_controller.dart';
import '../../../../../models/loan.dart';
import '../create/operations_admin_loans_create_page.dart';
import '../details/operations_admin_loan_details_page.dart';

class OperationsAdminLoansListPage extends StatelessWidget {
  final OperationsAdminLoansListController con = Get.find<OperationsAdminLoansListController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Column(
          children: [
          // Header como Clientes (una sola barra, sin AppBar duplicado)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
            child: Row(
              children: [
                const Text(
                  'Préstamos',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  tooltip: 'Filtros',
                  onPressed: () => _showFiltersDialog(context, con),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refrescar',
                  onPressed: () => con.loadLoans(),
                ),
              ],
            ),
          ),
          // Estadísticas
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: GetBuilder<OperationsAdminLoansListController>(
                builder: (con) => Card(
                  color: Colors.indigo.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        _statPill('Préstamos', '${con.statsTotalLoans.value}', Colors.indigo),
                        _statPill('Monto', _money(con.statsLoanAmount.value), Colors.green),
                        _statPill('Impuestos', _money(con.statsTaxAmount.value), Colors.purple),
                        _statPill('Total', _money(con.statsTotalAmount.value), Colors.blue),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Barra de búsqueda
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GetBuilder<OperationsAdminLoansListController>(
                builder: (con) => TextField(
                  controller: con.searchController,
                  onChanged: (value) => con.searchQuery.value = value,
                  decoration: InputDecoration(
                    hintText: 'Buscar por cliente, RUC/DNI o ID de préstamo',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: con.searchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: con.clearSearch,
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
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
        floatingActionButton: FloatingActionButton.extended(
          heroTag: "loans_fab",
          onPressed: () async {
            await Get.to(() => const OperationsAdminLoansCreatePage());
            con.loadLoans();
          },
          backgroundColor: Colors.indigo[600],
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('Crear Préstamo'),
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
                const SizedBox(height: 8),
                Text(
                  'Presiona el botón + para crear un nuevo préstamo',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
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
          separatorBuilder: (_, __) => const Divider(height: 1),
          padding: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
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
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.indigo[100],
          child: Icon(Icons.account_balance, color: Colors.indigo[700]),
        ),
        title: Text(
          loan.client?.name ?? 'Cliente no disponible',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (loan.date != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Fecha: ${_formatDate(loan.date!)}'),
              ),
            if (loan.client?.vat != null && loan.client!.vat!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('RUC/DNI: ${loan.client!.vat}'),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      'Monto: ${currencyFormat.format(loan.loanAmount ?? 0)}',
                      style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Flexible(
                    child: Text(
                      'Total: ${currencyFormat.format(loan.totalAmount ?? 0)}',
                      style: TextStyle(color: Colors.blue[700], fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      'Pagado: ${currencyFormat.format(loan.payments ?? 0)}',
                      style: TextStyle(color: Colors.green[600], fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Flexible(
                    child: Text(
                      'Saldo: ${currencyFormat.format(loan.balance ?? 0)}',
                      style: TextStyle(color: Colors.orange[700], fontSize: 12, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            if (loan.quotas != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Cuotas: ${loan.quotas}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatusChip(loan.status),
            IconButton(
              icon: const Icon(Icons.list_alt, color: Colors.teal, size: 22),
              tooltip: 'Ver cuotas',
              onPressed: () async {
                await Get.to(
                  () => const OperationsAdminLoanDetailsPage(),
                  arguments: loan,
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue, size: 22),
              onPressed: () async {
                await Get.to(
                  () => const OperationsAdminLoansCreatePage(),
                  arguments: loan,
                );
                con.loadLoans();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
              onPressed: () => con.deleteLoan(loan.id!),
            ),
          ],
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
        text = 'Abierto';
        break;
      case 'in process':
      case 'in_process':
        color = Colors.blue;
        text = 'En proceso';
        break;
      case 'close':
      case 'closed':
        color = Colors.grey;
        text = 'Cerrado';
        break;
      case 'canceled':
      case 'cancelled':
        color = Colors.red;
        text = 'Cancelado';
        break;
      default:
        color = Colors.grey;
        text = status ?? 'N/A';
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  Widget _statPill(String label, String value, MaterialColor color) {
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

  String _money(double v) => NumberFormat.currency(symbol: '\$', decimalDigits: 2).format(v);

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
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Fecha desde',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                controller: TextEditingController(text: con.filterDateFrom.value),
                readOnly: true,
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
              ),
              const SizedBox(height: 16),
              // Filtro por fecha hasta
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Fecha hasta',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                controller: TextEditingController(text: con.filterDateTo.value),
                readOnly: true,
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
              ),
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
