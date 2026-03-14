import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/routes/app_routes.dart';
import 'package:flutter_bookingtable/client/controllers/UserController.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 2)); // giả lập loading

    try {
      final userController = Get.find<UserController>();
      
      if (mounted) {
        if (userController.isLoggedIn) {
          // Đã đăng nhập, check role để redirect
          final role = userController.role;
          if (role == 'admin') {
            Get.offAllNamed(AppRoutes.adminHome);
          } else {
            Get.offAllNamed(AppRoutes.home);
          }
        } else {
          // Chưa đăng nhập, chuyển đến login
          Get.offAllNamed(AppRoutes.login);
        }
      }
    } catch (e) {
      // Nếu có lỗi, fallback về login
      if (mounted) {
        Get.offAllNamed(AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
