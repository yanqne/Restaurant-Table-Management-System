import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/controllers/UserController.dart';
import 'package:flutter_bookingtable/client/data/models/UserRole.dart';
import 'package:flutter_bookingtable/client/routes/app_routes.dart';
import 'package:flutter_bookingtable/client/widgets/logout_widget.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showLogoutDialog() {
    LogoutWidget.showLogoutDialog(
      title: 'Xác nhận đăng xuất',
      content: 'Bạn có chắc chắn muốn đăng xuất?',
      successMessage: 'Bạn đã đăng xuất thành công',
    );
  }

  @override
  Widget build(BuildContext context) {
    final userCtrl = UserController.to;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang chủ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Get.toNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: Center(
        child: Obx(() {
          final u = userCtrl.user.value;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(u != null ?
              'Xin chào, '
                  '${u.role == userRoleToKeyString(UserRole.user) ?
                    userRoleToString(UserRole.user) :
                    userRoleToString(UserRole.admin)} - ${u.name}' :
              'Xin chào'),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.table_bar),
                label: const Text('Quản lý bàn'),
                onPressed: () => Get.toNamed(AppRoutes.tables),
              ),
            ],
          );
        }),
      ),
    );
  }
}
