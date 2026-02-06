import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'operations_admin_companies_list_controller.dart';
import '../../../../../models/company.dart';
import '../edit/operations_admin_companies_edit_page.dart';

class OperationsAdminCompaniesListPage extends StatelessWidget {
  final OperationsAdminCompaniesListController con = Get.find<OperationsAdminCompaniesListController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Empresas'),
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refrescar',
              onPressed: () => con.loadCompanies(),
            ),
          ],
        ),
        body: GetBuilder<OperationsAdminCompaniesListController>(
          builder: (con) {
            if (con.loading.value) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

              if (con.errorMessage.value.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        con.errorMessage.value,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => con.loadCompanies(),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                );
              }

              if (con.companies.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.business_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay empresas registradas',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Toca el botón + para crear una empresa',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

              return RefreshIndicator(
                onRefresh: () async => con.loadCompanies(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: con.companies.length,
                  itemBuilder: (context, index) {
                    final company = con.companies[index];
                    return _buildCompanyCard(context, company);
                  },
                ),
              );
            },
          ),
        floatingActionButton: FloatingActionButton(
          heroTag: "companies_fab",
          onPressed: () {
            // TODO: Implementar creación de empresa
            Get.snackbar(
              'Próximamente',
              'La funcionalidad de crear empresa estará disponible pronto',
              backgroundColor: Colors.blue,
              colorText: Colors.white,
            );
          },
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        ),
    );
  }

  Widget _buildCompanyCard(
    BuildContext context,
    Company company,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: Colors.blue[100],
          child: Icon(
            Icons.business,
            color: Colors.blue[700],
          ),
        ),
        title: Text(
          company.name ?? 'Sin nombre',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            if (company.address != null && company.address!.isNotEmpty)
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      company.address!,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ],
              ),
            if (company.vat != null && company.vat!.isNotEmpty)
              Row(
                children: [
                  Icon(Icons.numbers, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'VAT: ${company.vat}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            if (company.apiMigo != null && company.apiMigo!.isNotEmpty)
              Row(
                children: [
                  Icon(Icons.api, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'API Migo: ${company.apiMigo}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            if (company.apiApp != null && company.apiApp!.isNotEmpty)
              Row(
                children: [
                  Icon(Icons.apps, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'API App: ${company.apiApp}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _editCompany(company);
                break;
              case 'delete':
                con.deleteCompany(company.id.toString());
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Eliminar'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editCompany(Company company) async {
    final result = await Get.to(
      () => const OperationsAdminCompaniesEditPage(),
      arguments: company,
    );
    // Esperar un momento para que la navegación se complete
    await Future.delayed(const Duration(milliseconds: 300));
    // Siempre recargar cuando regresa
    print('🔄 Regresando de edición, recargando lista...');
    await con.loadCompanies();
    // Forzar actualización del GetBuilder
    con.update();
  }
}
