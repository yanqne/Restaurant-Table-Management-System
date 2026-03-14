import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

class AdminFloorPage extends StatefulWidget {
  @override
  _AdminFloorPageState createState() => _AdminFloorPageState();
}

class _AdminFloorPageState extends State {
  final CollectionReference floorsRef =
  FirebaseFirestore.instance.collection('floors');

  String _searchQuery = "";

  /// Thêm tầng mới
  Future _addFloor() async {
    TextEditingController numberCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        String? errorMessage;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text("Thêm tầng mới"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(errorMessage!,
                        style: const TextStyle(color: Colors.red)),
                  ),
                TextField(
                  controller: numberCtrl,
                  decoration: const InputDecoration(labelText: "Số tầng"),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[1-9][0-9]*')),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Hủy")),
              ElevatedButton(
                child: const Text("Thêm"),
                onPressed: () async {
                  final int? floorNumber =
                  int.tryParse(numberCtrl.text.trim());
                  if (floorNumber == null) {
                    setDialogState(
                            () => errorMessage = "Vui lòng nhập số hợp lệ");
                    return;
                  }

                  // Kiểm tra trùng
                  final existing = await floorsRef
                      .where('number', isEqualTo: floorNumber)
                      .get();
                  if (existing.docs.isNotEmpty) {
                    setDialogState(() =>
                    errorMessage = "Tầng $floorNumber đã tồn tại");
                    return;
                  }

                  await floorsRef.add({
                    "number": floorNumber,
                    "isDeleted": false,
                  });
                  if (mounted) Navigator.pop(context);
                },
              )
            ],
          ),
        );
      },
    );


  }

  /// Chỉnh sửa tầng
  Future _editFloor(String id, int currentNumber) async {
    TextEditingController numberCtrl =
    TextEditingController(text: currentNumber.toString());

    await showDialog(
      context: context,
      builder: (context) {
        String? errorMessage;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text("Chỉnh sửa tầng"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(errorMessage!,
                        style: const TextStyle(color: Colors.red)),
                  ),
                TextField(
                  controller: numberCtrl,
                  decoration: const InputDecoration(labelText: "Số tầng"),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[1-9][0-9]*')),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Hủy")),
              ElevatedButton(
                child: const Text("Lưu"),
                onPressed: () async {
                  final int? newNumber =
                  int.tryParse(numberCtrl.text.trim());
                  if (newNumber == null) {
                    setDialogState(
                            () => errorMessage = "Vui lòng nhập số hợp lệ");
                    return;
                  }

                  // Nếu số không đổi thì bỏ qua
                  if (newNumber == currentNumber) {
                    Navigator.pop(context);
                    return;
                  }

                  // Kiểm tra trùng
                  final existing = await floorsRef
                      .where('number', isEqualTo: newNumber)
                      .get();
                  if (existing.docs.isNotEmpty) {
                    setDialogState(() =>
                    errorMessage = "Tầng $newNumber đã tồn tại");
                    return;
                  }

                  await floorsRef.doc(id).update({"number": newNumber});
                  if (mounted) Navigator.pop(context);
                },
              )
            ],
          ),
        );
      },
    );


  }

  /// Xóa tầng (có confirm)
  Future<void> _deleteFloor(String id, int number) async {
// Kiểm tra có bàn nào đang ở tầng này không
    final tablesRef = FirebaseFirestore.instance.collection('tables');
    final relatedTables = await tablesRef.where('floor', isEqualTo: number).get();

    if (relatedTables.docs.isNotEmpty) {
// Nếu có bàn -> thông báo lỗi
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Không thể xóa"),
          content: Text("Tầng $number vẫn còn ${relatedTables.docs.length} bàn. Vui lòng xóa hoặc di chuyển bàn trước."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Đóng"),
            ),
          ],
        ),
      );
      return;
    }

// Nếu không có bàn thì cho phép confirm xóa
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: Text("Bạn có chắc muốn xóa tầng $number không?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Xóa"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await floorsRef.doc(id).delete();
    }
  }


  /// Lấy danh sách tầng realtime
  Stream _getFloors() {
    return floorsRef.orderBy("number").snapshots();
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: TextField(
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Tìm theo số tầng...",
                  hintStyle: const TextStyle(color: Colors.white),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.02),
                  contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder(
                stream: _getFloors(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data!.docs.where((d) {
                    final data = d.data() as Map<String, dynamic>;
                    return _searchQuery.isEmpty ||
                        data["number"].toString().contains(_searchQuery);
                  }).toList();

                  if (docs.isEmpty) {
                    return const Center(child: Text("Không có tầng nào"));
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemCount: docs.length,
                    itemBuilder: (context, i) {
                      final floor = docs[i].data() as Map<String, dynamic>;
                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.blue,
                            child: Icon(Icons.layers, color: Colors.white),
                          ),
                          title: Text("Tầng ${floor['number']}"),
                          onTap: () => _editFloor(docs[i].id, floor['number'] as int),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: "Xóa tầng",
                            onPressed: () => _deleteFloor(docs[i].id, floor['number'] as int),
                          ),
                          // trailing: Switch(
                          //   value: !(floor['isDeleted'] == true),
                          //   activeColor: Colors.green,
                          //   inactiveThumbColor: Colors.red,
                          //   onChanged: (val) async {
                          //     await floorsRef.doc(docs[i].id).update({
                          //       "isDeleted": !val, // nếu val = true nghĩa là bật -> isDeleted = false
                          //     });
                          //   },
                          // ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addFloor,
        backgroundColor: const Color(0xFF00B4DB),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );


  }
}