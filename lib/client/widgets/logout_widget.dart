import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/controllers/UserController.dart';
import 'package:flutter_bookingtable/client/routes/app_routes.dart';
import 'package:get/get.dart';

class LogoutWidget {
  static void showLogoutDialog({
    required String title,
    required String content,
    required String successMessage,
  }) {
    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back(); // Đóng dialog
              await _performLogout(successMessage);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  static Future<void> _performLogout(String successMessage) async {
    try {
      final userController = Get.find<UserController>();
      
      // Hiển thị loading
      Get.dialog(
        const Center(
          child: CircularProgressIndicator(),
        ),
        barrierDismissible: false,
      );

      // Thực hiện đăng xuất
      await userController.signOut();
      
      // Đóng loading dialog
      Get.back();
      
      // Redirect về login screen
      Get.offAllNamed(AppRoutes.login);
      
      // Hiển thị thông báo thành công
      Get.snackbar(
        'Thành công',
        successMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      // Đóng loading dialog nếu có lỗi
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      
      // Hiển thị thông báo lỗi
      Get.snackbar(
        'Lỗi',
        'Có lỗi xảy ra khi đăng xuất: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  static Widget logoutButton({
    required VoidCallback onPressed,
    String? tooltip,
  }) {
    return IconButton(
      icon: const Icon(Icons.logout),
      onPressed: onPressed,
      tooltip: tooltip ?? 'Đăng xuất',
    );
  }
}
