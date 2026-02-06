import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'operations_admin_terms_list_controller.dart';
import '../../../../../models/terms.dart';

class OperationsAdminTermsListPage extends StatelessWidget {
  final OperationsAdminTermsListController con = Get.find<OperationsAdminTermsListController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header con título y botón de refrescar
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
                  'Términos de Pago',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refrescar',
                  onPressed: () {
                    con.loadTerms();
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GetBuilder<OperationsAdminTermsListController>(
              builder: (con) => TextField(
                controller: con.searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre o código',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: con.searchController.text.isNotEmpty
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
          Expanded(
            child: _buildTermsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "terms_fab",
        onPressed: () => _createTerms(),
        backgroundColor: Colors.purple[600],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Crear Término'),
      ),
    );
  }

  Widget _buildTermsList() {
    return GetBuilder<OperationsAdminTermsListController>(
      builder: (con) {
        if (con.loading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Cargando términos...'),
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
                  onPressed: () => con.loadTerms(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }
        
        if (con.terms.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.schedule_outlined, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No hay términos registrados',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Presiona el botón + para crear un nuevo término',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        
        if (con.filteredTerms.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'No se encontraron resultados',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Intenta con otros términos de búsqueda',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          );
        }
        
        return RefreshIndicator(
          onRefresh: () async => con.loadTerms(),
          child: ListView.separated(
            itemCount: con.filteredTerms.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            padding: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
            itemBuilder: (context, index) {
              final terms = con.filteredTerms[index];
              return _buildTermsCard(context, terms, con);
            },
          ),
        );
      },
    );
  }

  Widget _buildTermsCard(
    BuildContext context,
    Terms terms,
    OperationsAdminTermsListController controller,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.purple[100],
          child: Icon(Icons.schedule, color: Colors.purple[700]),
        ),
        title: Text(
          terms.name ?? 'Sin nombre',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (terms.codigo != null && terms.codigo!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Código: ${terms.codigo}'),
              ),
            if (terms.daysToPay != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('Días de pago: ${terms.daysToPay}'),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue, size: 22),
              onPressed: () => _editTerms(terms),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
              onPressed: () {
                if (terms.id != null) {
                  con.deleteTerms(terms.id!);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editTerms(Terms terms) async {
    final result = await Get.toNamed(
      '/admin/terms/edit',
      arguments: terms,
    );
    // Esperar un momento para que la navegación se complete
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Si se actualizó exitosamente (result == true), mostrar mensaje y recargar
    if (result == true) {
      Get.snackbar(
        '✅ Término Actualizado',
        'El término se ha actualizado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
      print('🔄 Regresando de edición exitosa, recargando lista...');
    }
    
    // Siempre recargar cuando regresa
    await con.loadTerms();
    // Forzar actualización del GetBuilder
    con.update();
  }

  Future<void> _createTerms() async {
    final result = await Get.toNamed('/admin/terms/create');
    await Future.delayed(const Duration(milliseconds: 300));
    
    if (result == true) {
      Get.snackbar(
        '✅ Término Creado',
        'El término se ha creado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(10),
        borderRadius: 10,
      );
      print('🔄 Regresando de creación exitosa, recargando lista...');
    }
    
    await con.loadTerms();
    con.update();
  }
}
