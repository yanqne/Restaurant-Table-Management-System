import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminEmployeePage extends StatefulWidget {
  @override
  _AdminEmployeePageState createState() => _AdminEmployeePageState();
}

class _AdminEmployeePageState extends State<AdminEmployeePage> {
  final CollectionReference employeesRef =
      FirebaseFirestore.instance.collection('employees');

  Future<void> _addEmployee() async {
    TextEditingController nameCtrl = TextEditingController();
    TextEditingController emailCtrl = TextEditingController();
    TextEditingController passwordCtrl = TextEditingController();
    TextEditingController addressCtrl = TextEditingController();
    String selectedRole = "user"; // mặc định User

    await showDialog(
      context: context,
      builder: (context) {
        String? errorMessage;

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text("Thêm nhân viên"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (errorMessage != null)
                      Text(errorMessage!,
                          style: TextStyle(color: Colors.red, fontSize: 14)),
                    TextField(
                        controller: nameCtrl,
                        decoration: InputDecoration(labelText: "Tên nhân viên")),
                    DropdownButtonFormField<String>(
                      value: selectedRole,
                      decoration: InputDecoration(labelText: "Vai trò"),
                      items: ["admin", "user"].map((role) {
                        return DropdownMenuItem(
                            value: role, child: Text(role));
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() {
                          selectedRole = value!;
                        });
                      },
                    ),
                    TextField(
                        controller: emailCtrl,
                        decoration: InputDecoration(labelText: "Email")),
                    TextField(
                        controller: passwordCtrl,
                        decoration:
                            InputDecoration(labelText: "Password"),
                        obscureText: true),
                    TextField(
                        controller: addressCtrl,
                        decoration: InputDecoration(labelText: "Địa chỉ")),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    child: Text("Hủy"),
                    onPressed: () => Navigator.pop(context)),
                ElevatedButton(
                  child: Text("Lưu"),
                  onPressed: () async {
                    if (nameCtrl.text.isEmpty ||
                        emailCtrl.text.isEmpty ||
                        passwordCtrl.text.isEmpty) {
                      setStateDialog(() =>
                          errorMessage = "Vui lòng nhập đầy đủ thông tin");
                      return;
                    }

                    try {
                      // 🔹 1. Check trùng email trong Firestore
                      final existing = await employeesRef
                          .where("email", isEqualTo: emailCtrl.text.trim())
                          .get();
                      if (existing.docs.isNotEmpty) {
                        setStateDialog(() => errorMessage =
                            "Email đã tồn tại trong danh sách nhân viên");
                        return;
                      }

                      // 🔹 2. Tạo user trên FirebaseAuth
                      UserCredential userCredential =
                          await FirebaseAuth.instance
                              .createUserWithEmailAndPassword(
                        email: emailCtrl.text.trim(),
                        password: passwordCtrl.text.trim(),
                      );

                      // 🔹 3. Lưu thông tin vào Firestore
                      await employeesRef
                          .doc(userCredential.user!.uid)
                          .set({
                        "uid": userCredential.user!.uid,
                        "name": nameCtrl.text.trim(),
                        "role": selectedRole,
                        "email": emailCtrl.text.trim(),
                        "address": addressCtrl.text.trim(),
                      });

                      Navigator.pop(context); // đóng dialog nếu thành công
                    } on FirebaseAuthException catch (e) {
                      if (e.code == 'email-already-in-use') {
                        setStateDialog(() =>
                            errorMessage =
                                "Email đã tồn tại trong Authentication");
                      } else {
                        setStateDialog(
                            () => errorMessage = "Lỗi Auth: ${e.message}");
                      }
                    } catch (e) {
                      setStateDialog(() => errorMessage = "Lỗi: $e");
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteEmployee(String uid) async {
    try {
      // 1️⃣ Gọi API Python để xoá user trong Firebase Authentication
      final url = Uri.parse("http://10.0.3.2:5000/delete_user");
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"uid": uid}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode != 200 || data["success"] != true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Lỗi xoá Auth: ${data['error']}")),
        );
        return;
      }

      // 2️⃣ Nếu xoá Auth thành công → xoá document Firestore
      await employeesRef.doc(uid).delete();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Đã xóa nhân viên và tài khoản Auth')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Xóa thất bại: $e')),
      );
    }
  }

  _showEmployeeDetail(DocumentSnapshot doc) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EmployeeDetailPage(
          doc: doc,
          onUpdate: (updatedData) async {
            await employeesRef.doc(doc.id).update(updatedData);
            setState(() {});
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x00000000), Color(0x1000BCD4)],
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: employeesRef.snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData)
              return Center(child: CircularProgressIndicator());
            final docs = snapshot.data!.docs;

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final emp = docs[index].data() as Map<String, dynamic>;
                return Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text(emp['name'],
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text("Vai trò: ${emp['role']}"),
                    onTap: () => _showEmployeeDetail(docs[index]),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteEmployee(docs[index].id),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addEmployee,
        backgroundColor: const Color(0xFF00B4DB),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class EmployeeDetailPage extends StatefulWidget {
  final DocumentSnapshot doc;
  final Function(Map<String, dynamic>) onUpdate;

  const EmployeeDetailPage({required this.doc, required this.onUpdate});

  @override
  _EmployeeDetailPageState createState() => _EmployeeDetailPageState();
}

class _EmployeeDetailPageState extends State<EmployeeDetailPage> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('employees')
          .doc(widget.doc.id)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: Text("Chi tiết nhân viên")),
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        final empData = snapshot.data!.data() as Map<String, dynamic>;

    Future<void> _editEmployee() async {
      TextEditingController nameCtrl =
          TextEditingController(text: empData['name']);
      TextEditingController addressCtrl =
          TextEditingController(text: empData['address']);
      String selectedRole = empData['role'] ?? "user";

      await showDialog(
        context: context,
        builder: (context) {
          String? errorMessage;

          return StatefulBuilder(
            builder: (context, setStateDialog) {
              return AlertDialog(
                title: Text("Sửa nhân viên"),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (errorMessage != null)
                        Text(errorMessage!,
                            style: TextStyle(color: Colors.red, fontSize: 14)),
                      TextField(
                          controller: nameCtrl,
                          decoration:
                              InputDecoration(labelText: "Tên nhân viên")),
                      DropdownButtonFormField<String>(
                        value: selectedRole,
                        decoration: InputDecoration(labelText: "Vai trò"),
                        items: ["admin", "user"].map((role) {
                          return DropdownMenuItem(
                              value: role, child: Text(role));
                        }).toList(),
                        onChanged: (value) {
                          setStateDialog(() {
                            selectedRole = value!;
                          });
                        },
                      ),
                      TextField(
                          controller: addressCtrl,
                          decoration: InputDecoration(labelText: "Địa chỉ")),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                      child: Text("Hủy"),
                      onPressed: () => Navigator.pop(context)),
                  ElevatedButton(
                    child: Text("Lưu"),
                    onPressed: () async {
                      final name = nameCtrl.text.trim();

                      if (name.length < 3) {
                        setStateDialog(() =>
                            errorMessage = "Tên phải có ít nhất 3 ký tự");
                        return;
                      }

                      await widget.onUpdate({
                        "name": name,
                        "role": selectedRole,
                        "address": addressCtrl.text,
                      });
                      Navigator.pop(context);
                    },
                  ),
                ],
              );
            },
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Chi tiết nhân viên"),
        backgroundColor: const Color(0xFF203A43),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: _editEmployee,
          )
        ],
      ),
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x00000000), Color(0x1000BCD4)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        empData['name'],
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Chip(
                        label: Text(empData['role']),
                        avatar: const Icon(Icons.verified_user, size: 18),
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text("Email"),
                        subtitle: Text(empData['email'] ?? ''),
                      ),
                      ListTile(
                        leading: const Icon(Icons.home_outlined),
                        title: const Text("Địa chỉ"),
                        subtitle: Text(empData['address'] ?? ''),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.lock_reset),
                              onPressed: () async {
                                await FirebaseAuth.instance
                                    .sendPasswordResetEmail(
                                        email: empData['email']);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text("Đã gửi email reset mật khẩu")),
                                );
                              },
                              label: const Text("Reset mật khẩu"),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00B4DB),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.edit),
                              onPressed: _editEmployee,
                              label: const Text("Chỉnh sửa"),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
      },
    );
  }
}
