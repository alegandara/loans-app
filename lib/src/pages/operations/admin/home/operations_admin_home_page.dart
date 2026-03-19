import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../customers/list/operations_admin_customers_list_page.dart';
import '../customers/list/operations_admin_customers_list_controller.dart';
import '../loans/list/operations_admin_loans_list_page.dart';
import '../loans/list/operations_admin_loans_list_controller.dart';
import 'operations_admin_home_controller.dart';

class OperationsAdminHomePage extends StatelessWidget {
  OperationsAdminHomeController con = Get.put(OperationsAdminHomeController());
  // Registrar los controladores de las listas una sola vez (temporalmente sin Términos)
  final OperationsAdminCustomersListController customersListCon = Get.put(OperationsAdminCustomersListController(), permanent: true);
  final OperationsAdminLoansListController loansListCon = Get.put(OperationsAdminLoansListController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    // Si se pasa un tabIndex como argumento, establecerlo (solo 0 o 1: Préstamos, Clientes)
    final arguments = Get.arguments;
    if (arguments != null && arguments is Map && arguments['tabIndex'] != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final idx = arguments['tabIndex'] as int;
        con.changeTab(idx.clamp(0, 1));
      });
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Panel Administrativo',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.offNamedUntil('/home', (route) => false),
          tooltip: 'Regresar',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showLogoutDialog(),
            tooltip: 'Cerrar Sesión',
          ),
        ],
      ),
      bottomNavigationBar: _bottomBar(),
      body: Obx(() {
        return IndexedStack(
          index: con.indexTab.value.clamp(0, 1),
          children: [
            OperationsAdminLoansListPage(),       // 0: Préstamos
            OperationsAdminCustomersListPage(),   // 1: Clientes
            // Temporalmente oculto: Términos
          ],
        );
      })
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Está seguro que desea cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back(); // Cerrar el diálogo
              con.logout(); // Ejecutar logout
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar() {
    return Obx(() => BottomNavigationBar(
      type: BottomNavigationBarType.fixed, // Importante para más de 3 items
      backgroundColor: Colors.blueGrey,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.black,
      currentIndex: con.indexTab.value.clamp(0, 1),
      onTap: (index) {
        con.changeTab(index.clamp(0, 1));
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.account_balance),
          label: 'Préstamos',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people),
          label: 'Clientes',
        ),
        // Temporalmente oculto: Términos
      ],
    ));
  }
}
