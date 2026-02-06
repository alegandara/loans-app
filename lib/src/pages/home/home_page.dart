import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../operations/admin/home/operations_admin_home_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final userStorage = GetStorage();
    final userName = userStorage.read('_user_name') ?? 'Usuario';
    final userLastname = userStorage.read('_user_lastname') ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistema de Préstamos'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Get.dialog(
                AlertDialog(
                  title: const Text('Cerrar Sesión'),
                  content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () {
                        GetStorage().remove('_token');
                        GetStorage().remove('user');
                        Get.offAllNamed('/');
                      },
                      child: const Text('Cerrar Sesión'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue[50]!,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Saludo de bienvenida
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '¡Bienvenido!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '$userName $userLastname',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Gestiona tu sistema de préstamos de manera eficiente',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Título de sección
                Text(
                  'Módulos Principales',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Grid de módulos
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.1,
                    children: [
                      _buildModuleCard(
                        context,
                        'Clientes',
                        Icons.people,
                        Colors.green,
                        '/admin/home',
                        tabIndex: 1,
                      ),
                      _buildModuleCard(
                        context,
                        'Términos',
                        Icons.schedule,
                        Colors.purple,
                        '/admin/home',
                        tabIndex: 2,
                      ),
                      _buildModuleCard(
                        context,
                        'Préstamos',
                        Icons.account_balance,
                        Colors.indigo,
                        '/admin/home',
                        tabIndex: 0,
                      ),
                      _buildModuleCard(
                        context,
                        'Impuestos',
                        Icons.receipt,
                        Colors.red,
                        '/admin/taxes/list',
                      ),
                      _buildModuleCard(
                        context,
                        'Grupos',
                        Icons.group,
                        Colors.teal,
                        '/admin/groups/list',
                      ),
                      _buildModuleCard(
                        context,
                        'Períodos',
                        Icons.calendar_month,
                        Colors.cyan,
                        '/admin/periods/list',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModuleCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    String route, {
    int? tabIndex,
  }) {
    return GestureDetector(
      onTap: () {
        if (tabIndex != null && route == '/admin/home') {
          // Pasar el tabIndex como argumento
          Get.toNamed(route, arguments: {'tabIndex': tabIndex});
        } else {
          Get.toNamed(route);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Icon(
                icon,
                size: 30,
                color: color,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
