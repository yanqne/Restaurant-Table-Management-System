import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/routes/app_routes.dart';
import 'package:flutter_bookingtable/client/controllers/UserController.dart';
import 'package:flutter_bookingtable/client/widgets/logout_widget.dart';
import 'package:flutter_bookingtable/pages_admin/admin_floor_page.dart';
import 'package:get/get.dart';
import 'admin_menu_page.dart';
import 'admin_table_page.dart';
import 'admin_employee_page.dart';
import 'admin_report_page.dart';
import 'admin_invoice_page.dart';
import 'admin_food_type_page.dart';
import 'admin_client_page.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _selectedIndex = 0;

  static List<Widget> _pages = [
    AdminMenuPage(),
    AdminTablePage(),
    AdminFloorPage(),
    AdminEmployeePage(),
    AdminReportPage(),
    AdminInvoicePage(),
    AdminFoodTypePage(),
    AdminClientPage(), 
  ];

  static const List<String> _titles = [
    "Quản lý món",
    "Quản lý bàn",
    "Quản lý tầng",
    "Quản lý nhân viên",
    "Báo cáo",
    "Hóa đơn",
    "Loại Đồ Ăn",
    "Khách hàng",
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _navigateToPage(String route) {
    Get.toNamed(route);
  }

  void _logout() {
    LogoutWidget.showLogoutDialog(
      title: 'Xác nhận đăng xuất',
      content: 'Bạn có chắc chắn muốn đăng xuất khỏi admin panel?',
      successMessage: 'Bạn đã đăng xuất khỏi admin panel',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        centerTitle: true,
        backgroundColor: const Color(0xFF203A43),
        actions: [
          LogoutWidget.logoutButton(
            onPressed: _logout,
            tooltip: 'Đăng xuất khỏi admin panel',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: const Color(0xFF00B4DB),
        unselectedItemColor: Colors.grey,
        backgroundColor: const Color(0xFF203A43),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: "Món ăn",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.table_bar),
            label: "Bàn",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business),
            label: "Tầng",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: "Nhân viên",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Báo cáo",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: "Hóa đơn",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: "Loại Đồ Ăn",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Khách hàng"
            ),
        ],
      ),
    );
  }
}
