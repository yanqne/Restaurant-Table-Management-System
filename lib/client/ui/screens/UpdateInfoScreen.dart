import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/controllers/UserController.dart';
import 'package:get/get.dart';

class UpdateInfoScreen extends StatefulWidget {
  const UpdateInfoScreen({super.key});

  @override
  State<UpdateInfoScreen> createState() => _UpdateInfoScreenState();
}

class _UpdateInfoScreenState extends State<UpdateInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final u = UserController.to.user.value;
    _nameCtrl.text = u?.name ?? '';
    _addressCtrl.text = u?.address ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final userCtrl = UserController.to;

    return Scaffold(
      appBar: AppBar(title: const Text('Đổi thông tin')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Họ tên
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Họ & Tên'),
              validator: (v) => (v == null || v.isEmpty) ? 'Nhập tên' : null,
            ),
            const SizedBox(height: 20),
            // Địa chỉ
            TextFormField(
              controller: _addressCtrl,
              decoration: const InputDecoration(labelText: 'Địa chỉ'),
              validator: (v) => (v == null || v.isEmpty) ? 'Nhập địa chỉ' : null,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                await userCtrl.updateProfile(
                    name: _nameCtrl.text.trim(),
                    address: _addressCtrl.text.trim(),
                );
                Get.back();
                Get.snackbar('Thành công', 'Đã cập nhật thông tin');
              },
              child: const Text('Xác nhận'),
            )
          ],
        ),
      ),
    );
  }
}
