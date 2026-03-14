import 'package:flutter_bookingtable/client/middlewares/role_middleware.dart';
import 'package:flutter_bookingtable/client/routes/app_routes.dart';
import 'package:flutter_bookingtable/client/ui/screens/ChangePasswordScreen.dart';
import 'package:flutter_bookingtable/client/ui/screens/HomeScreen.dart';
import 'package:flutter_bookingtable/client/ui/screens/OrderManagementScreen.dart';
import 'package:flutter_bookingtable/client/ui/screens/OrderScreen.dart';
import 'package:flutter_bookingtable/client/ui/screens/SettingsScreen.dart';
import 'package:flutter_bookingtable/client/ui/screens/TableDetaliScreen.dart';
import 'package:flutter_bookingtable/client/ui/screens/TableScreen.dart';
import 'package:flutter_bookingtable/client/ui/screens/UpdateInfoScreen.dart';
import 'package:flutter_bookingtable/client/ui/screens/login_screen.dart';
import 'package:flutter_bookingtable/client/ui/screens/splash_screen.dart';
import 'package:flutter_bookingtable/pages_admin/admin_home.dart';
import 'package:flutter_bookingtable/pages_admin/admin_menu_page.dart';
import 'package:flutter_bookingtable/pages_admin/admin_table_page.dart';
import 'package:flutter_bookingtable/pages_admin/admin_employee_page.dart';
import 'package:flutter_bookingtable/pages_admin/admin_report_page.dart';
import 'package:flutter_bookingtable/pages_admin/admin_invoice_page.dart';
import 'package:get/get.dart';

class AppPages {
  static final pages = <GetPage>[
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.home, page: () => const HomeScreen()),
    GetPage(name: AppRoutes.login, page: () => const LoginScreen()),
    GetPage(name: AppRoutes.tables, page: () => const TablesScreen()),
    GetPage(name: AppRoutes.tableDetail, page: () => const TableDetailScreen()),
    GetPage(name: AppRoutes.settings, page: () => const SettingsScreen()),
    GetPage(name: AppRoutes.updateInfo, page: () => const UpdateInfoScreen()),
    GetPage(name: AppRoutes.changePassword, page: () => const ChangePasswordScreen()),
    GetPage(name: AppRoutes.order, page: () => const OrderScreen()),
    GetPage(name: AppRoutes.orderManagement, page: () => const OrderManagementScreen()),
    GetPage(
        name: AppRoutes.thongKe,
        page: () => const ChangePasswordScreen(),
        middlewares: [RoleMiddleware("admin")], // Chỉ admin mới vào được page này
    ),
    
    // Admin pages - chỉ admin mới có thể truy cập
    GetPage(
        name: AppRoutes.adminHome,
        page: () => const AdminHomePage(),
        middlewares: [RoleMiddleware("admin")],
    ),
    GetPage(
        name: AppRoutes.adminMenu,
        page: () => AdminMenuPage(),
        middlewares: [RoleMiddleware("admin")],
    ),
    GetPage(
        name: AppRoutes.adminTable,
        page: () =>  AdminTablePage(),
        middlewares: [RoleMiddleware("admin")],
    ),
    GetPage(
        name: AppRoutes.adminEmployee,
        page: () =>  AdminEmployeePage(),
        middlewares: [RoleMiddleware("admin")],
    ),
    GetPage(
        name: AppRoutes.adminReport,
        page: () => const AdminReportPage(),
        middlewares: [RoleMiddleware("admin")],
    ),
    GetPage(
        name: AppRoutes.adminInvoice,
        page: () =>  AdminInvoicePage(),
        middlewares: [RoleMiddleware("admin")],
    ),
  ];
}
