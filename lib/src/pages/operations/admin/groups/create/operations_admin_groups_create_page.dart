import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../models/customer.dart';
import '../../../../../models/leader_select_option.dart';
import 'operations_admin_groups_create_controller.dart';

class OperationsAdminGroupsCreatePage extends StatelessWidget {
  const OperationsAdminGroupsCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final OperationsAdminGroupsCreateController con = Get.find<OperationsAdminGroupsCreateController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Grupo'),
        backgroundColor: Colors.teal[600],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: con.nameController,
                      decoration: InputDecoration(
                        labelText: 'Nombre *',
                        hintText: 'Ej: Grupo de Ventas',
                        prefixIcon: const Icon(Icons.group),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Obx(
                      () => DropdownButtonFormField<int?>(
                        value: con.selectedLeaderId.value,
                        decoration: InputDecoration(
                          labelText: 'Jefe de grupo (opcional)',
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Sin jefe'),
                          ),
                          ...con.leaders.map(
                            (LeaderSelectOption l) => DropdownMenuItem<int?>(
                              value: l.value,
                              child: Text(l.label.isNotEmpty ? l.label : (l.name ?? 'Líder ${l.value}')),
                            ),
                          ),
                        ],
                        onChanged: (v) => con.selectedLeaderId.value = v,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => SwitchListTile(
                        value: con.isActive.value,
                        onChanged: (v) => con.isActive.value = v,
                        title: const Text('Activo'),
                        subtitle: Text(con.isActive.value ? 'El grupo estará activo' : 'El grupo estará inactivo'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Participantes',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _openCustomerPicker(context, con),
                          icon: const Icon(Icons.person_add),
                          label: const Text('Agregar'),
                        ),
                      ],
                    ),
                    Obx(() {
                      if (con.selectedCustomerIds.isEmpty) {
                        return Text(
                          'Sin participantes',
                          style: TextStyle(color: Colors.grey[600]),
                        );
                      }
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: con.selectedCustomerIds
                            .map(
                              (id) => Chip(
                                label: Text(_customerLabel(con, id)),
                                onDeleted: () => con.removeCustomerById(id),
                              ),
                            )
                            .toList(),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                    label: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(
                    () => ElevatedButton.icon(
                      onPressed: con.isLoading.value ? null : con.createGroup,
                      icon: con.isLoading.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: Text(con.isLoading.value ? 'Guardando...' : 'Crear'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _customerLabel(OperationsAdminGroupsCreateController con, int id) {
    Customer? match;
    for (final c in con.selectedCustomers) {
      if (int.tryParse(c.id ?? '') == id) {
        match = c;
        break;
      }
    }
    if (match != null && (match.name ?? '').isNotEmpty) return match.name!;
    return 'Cliente $id';
  }

  Future<void> _openCustomerPicker(
    BuildContext context,
    OperationsAdminGroupsCreateController con,
  ) async {
    final TextEditingController search = TextEditingController();
    List<Customer> results = [];
    bool loading = false;

    await Get.dialog(
      AlertDialog(
        title: const Text('Agregar participantes'),
        content: StatefulBuilder(
          builder: (context, setState) {
            Future<void> doSearch(String q) async {
              setState(() => loading = true);
              try {
                results = await con.searchCustomersByName(q);
              } finally {
                setState(() => loading = false);
              }
            }

            return SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: search,
                    decoration: InputDecoration(
                      hintText: 'Buscar cliente por nombre',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () => doSearch(search.text),
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: doSearch,
                  ),
                  const SizedBox(height: 12),
                  if (loading) const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: results.length,
                      itemBuilder: (_, i) {
                        final c = results[i];
                        final id = int.tryParse(c.id ?? '');
                        final already = id != null && con.selectedCustomerIds.contains(id);
                        return ListTile(
                          title: Text(c.name ?? 'Sin nombre'),
                          subtitle: Text('ID: ${c.id ?? '-'}'),
                          trailing: already ? const Icon(Icons.check, color: Colors.green) : null,
                          onTap: () {
                            con.addCustomer(c);
                            setState(() {}); // refrescar check
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

