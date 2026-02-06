import 'package:flutter/material.dart';
import 'dart:async';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'src/pages/home/home_page.dart';
import 'src/pages/operations/admin/home/operations_admin_home_page.dart';
import 'src/pages/login/login_page.dart';
import 'src/pages/operations/admin/companies/list/operations_admin_companies_list_page.dart';
import 'src/pages/operations/admin/companies/edit/operations_admin_companies_edit_page.dart';
import 'src/pages/operations/admin/customers/edit/operations_admin_customers_edit_page.dart';
import 'src/pages/operations/admin/customers/create/operations_admin_customers_create_page.dart';
import 'src/pages/operations/admin/customers/create/operations_admin_customers_create_controller.dart';
import 'src/pages/operations/admin/customers/edit/operations_admin_customers_edit_controller.dart';
import 'src/pages/operations/admin/customers/list/operations_admin_customers_list_page.dart';
import 'src/pages/operations/admin/currencies/list/operations_admin_currencies_list_page.dart';
import 'src/pages/operations/admin/currencies/list/operations_admin_currencies_list_controller.dart';
import 'src/pages/operations/admin/currencies/create/operations_admin_currencies_create_page.dart';
import 'src/pages/operations/admin/currencies/create/operations_admin_currencies_create_controller.dart';
import 'src/pages/operations/admin/currencies/edit/operations_admin_currencies_edit_page.dart';
import 'src/pages/operations/admin/currencies/edit/operations_admin_currencies_edit_controller.dart';
import 'src/pages/operations/admin/terms/list/operations_admin_terms_list_page.dart';
import 'src/pages/operations/admin/terms/list/operations_admin_terms_list_controller.dart';
import 'src/pages/operations/admin/terms/create/operations_admin_terms_create_page.dart';
import 'src/pages/operations/admin/terms/create/operations_admin_terms_create_controller.dart';
import 'src/pages/operations/admin/terms/edit/operations_admin_terms_edit_page.dart';
import 'src/pages/operations/admin/terms/edit/operations_admin_terms_edit_controller.dart';
import 'src/pages/operations/admin/loans/list/operations_admin_loans_list_page.dart';
import 'src/pages/operations/admin/loans/create/operations_admin_loans_create_page.dart';
import 'src/pages/operations/admin/loans/details/operations_admin_loan_details_page.dart';
import 'src/pages/operations/admin/loans/details/operations_admin_loan_details_controller.dart';
import 'src/pages/operations/admin/taxes/list/operations_admin_taxes_list_page.dart';
import 'src/pages/operations/admin/taxes/list/operations_admin_taxes_list_controller.dart';
import 'src/pages/operations/admin/taxes/create/operations_admin_taxes_create_page.dart';
import 'src/pages/operations/admin/taxes/create/operations_admin_taxes_create_controller.dart';
import 'src/pages/operations/admin/taxes/edit/operations_admin_taxes_edit_page.dart';
import 'src/pages/operations/admin/taxes/edit/operations_admin_taxes_edit_controller.dart';
import 'src/pages/operations/admin/groups/list/operations_admin_groups_list_page.dart';
import 'src/pages/operations/admin/groups/create/operations_admin_groups_create_page.dart';
import 'src/pages/operations/admin/groups/create/operations_admin_groups_create_controller.dart';
import 'src/pages/operations/admin/groups/edit/operations_admin_groups_edit_page.dart';
import 'src/pages/operations/admin/groups/edit/operations_admin_groups_edit_controller.dart';
import 'src/pages/operations/admin/periods/list/operations_admin_periods_list_page.dart';
import 'src/pages/operations/admin/periods/create/operations_admin_periods_create_page.dart';
import 'src/pages/operations/admin/periods/create/operations_admin_periods_create_controller.dart';
import 'src/pages/operations/admin/periods/edit/operations_admin_periods_edit_page.dart';
import 'src/pages/operations/admin/periods/edit/operations_admin_periods_edit_controller.dart';
import 'src/pages/config/config_page.dart';
import 'src/providers/config_provider.dart';
import 'src/models/user.dart';

// Definir routeObserver globalmente para evitar conflictos
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

User userSession = User.fromJson(GetStorage().read('user')?? {});

void main() {
  runZonedGuarded(() async {
    await GetStorage.init();

    // Initialize global providers
    Get.put(ConfigProvider());

    // Desactivar logs de GetX
    Get.config(enableLog: false);

  runApp(const MyApp());
  }, (error, stack) {
    // Suprimir errores en consola para mantener salida limpia
  }, zoneSpecification: ZoneSpecification(
    print: (Zone self, ZoneDelegate parent, Zone zone, String line) {
      if (line.contains('📦 Enviando orden')) {
        parent.print(zone, line);
      }
    },
  ));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Sistema de Préstamos',
      debugShowCheckedModeBanner: false,
      initialRoute: userSession.id != null ? '/home' : '/',

      getPages: [
        GetPage(name: '/', page: ()=> LoginPage()),
        GetPage(name: '/home', page: ()=> HomePage()),
        GetPage(name: '/admin/home', page: ()=> OperationsAdminHomePage()),
        GetPage(name: '/config', page: ()=> ConfigPage()),

        // Admin routes
        GetPage(name: '/admin/companies/list', page: ()=> OperationsAdminCompaniesListPage()),
        GetPage(name: '/admin/companies/edit', page: ()=> OperationsAdminCompaniesEditPage()),
        GetPage(name: '/admin/customers/list', page: ()=> OperationsAdminCustomersListPage()),
        GetPage(
          name: '/admin/customers/edit',
          page: () => const OperationsAdminCustomersEditPage(),
          binding: BindingsBuilder(() {
            Get.put(OperationsAdminCustomersEditController());
          }),
        ),
        GetPage(
          name: '/admin/customers/create',
          page: () => const OperationsAdminCustomersCreatePage(),
          binding: BindingsBuilder(() {
            Get.put(OperationsAdminCustomersCreateController());
          }),
        ),
        GetPage(
          name: '/admin/currencies/list',
          page: () => OperationsAdminCurrenciesListPage(),
          binding: BindingsBuilder(() {
            Get.put(OperationsAdminCurrenciesListController(), permanent: true);
          }),
        ),
        GetPage(
          name: '/admin/currencies/create',
          page: () => const OperationsAdminCurrenciesCreatePage(),
          binding: BindingsBuilder(() {
            Get.put(OperationsAdminCurrenciesCreateController());
          }),
        ),
        GetPage(
          name: '/admin/currencies/edit',
          page: () => const OperationsAdminCurrenciesEditPage(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<OperationsAdminCurrenciesEditController>()) {
              Get.put(OperationsAdminCurrenciesEditController());
            }
          }),
        ),
        GetPage(
          name: '/admin/terms/list',
          page: () => OperationsAdminTermsListPage(),
          binding: BindingsBuilder(() {
            Get.put(OperationsAdminTermsListController(), permanent: true);
          }),
        ),
        GetPage(
          name: '/admin/terms/create',
          page: () => const OperationsAdminTermsCreatePage(),
          binding: BindingsBuilder(() {
            Get.put(OperationsAdminTermsCreateController());
          }),
        ),
        GetPage(
          name: '/admin/terms/edit',
          page: () => const OperationsAdminTermsEditPage(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<OperationsAdminTermsEditController>()) {
              Get.put(OperationsAdminTermsEditController());
            }
          }),
        ),
        GetPage(name: '/admin/loans/list', page: ()=> OperationsAdminLoansListPage()),
        GetPage(name: '/admin/loans/create', page: ()=> OperationsAdminLoansCreatePage()),
        GetPage(
          name: '/admin/loans/details',
          page: () => const OperationsAdminLoanDetailsPage(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<OperationsAdminLoanDetailsController>()) {
              Get.put(OperationsAdminLoanDetailsController());
            }
          }),
        ),
        GetPage(
          name: '/admin/taxes/list',
          page: () => OperationsAdminTaxesListPage(),
          binding: BindingsBuilder(() {
            Get.put(OperationsAdminTaxesListController(), permanent: true);
          }),
        ),
        GetPage(
          name: '/admin/taxes/create',
          page: () => const OperationsAdminTaxesCreatePage(),
          binding: BindingsBuilder(() {
            Get.put(OperationsAdminTaxesCreateController());
          }),
        ),
        GetPage(
          name: '/admin/taxes/edit',
          page: () => const OperationsAdminTaxesEditPage(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<OperationsAdminTaxesEditController>()) {
              Get.put(OperationsAdminTaxesEditController());
            }
          }),
        ),
        GetPage(
          name: '/admin/groups/list',
          page: () => const OperationsAdminGroupsListPage(),
        ),
        GetPage(
          name: '/admin/groups/create',
          page: () => const OperationsAdminGroupsCreatePage(),
          binding: BindingsBuilder(() {
            Get.put(OperationsAdminGroupsCreateController());
          }),
        ),
        GetPage(
          name: '/admin/groups/edit',
          page: () => const OperationsAdminGroupsEditPage(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<OperationsAdminGroupsEditController>()) {
              Get.put(OperationsAdminGroupsEditController());
            }
          }),
        ),
        GetPage(
          name: '/admin/periods/list',
          page: () => const OperationsAdminPeriodsListPage(),
        ),
        GetPage(
          name: '/admin/periods/create',
          page: () => const OperationsAdminPeriodsCreatePage(),
          binding: BindingsBuilder(() {
            Get.put(OperationsAdminPeriodsCreateController());
          }),
        ),
        GetPage(
          name: '/admin/periods/edit',
          page: () => const OperationsAdminPeriodsEditPage(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<OperationsAdminPeriodsEditController>()) {
              Get.put(OperationsAdminPeriodsEditController());
            }
          }),
        ),
      ],
      theme: ThemeData(
        primaryColor: Colors.blue,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      ),
      navigatorKey: Get.key,
      navigatorObservers: [routeObserver],
    );
  }
}