import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminFoodTypePage extends StatefulWidget {
  @override
  _AdminFoodTypePageState createState() => _AdminFoodTypePageState();
}

class _AdminFoodTypePageState extends State<AdminFoodTypePage> {
  final CollectionReference foodtypesRef =
      FirebaseFirestore.instance.collection("foodtypes");

  Future<void> _showFoodTypeDialog({DocumentSnapshot? item}) async {
    final nameController =
        TextEditingController(text: item != null ? item["name"] : "");
    bool hasQuantity = item != null ? (item["hasQuantity"] ?? false) : false;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(item == null ? "Thêm loại món" : "Chỉnh sửa loại món"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: "Tên loại món"),
                ),
                SwitchListTile(
                  title: Text("Theo số lượng"),
                  value: hasQuantity,
                  onChanged: (val) {
                    setDialogState(() => hasQuantity = val);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                child: Text("Hủy"),
                onPressed: () => Navigator.pop(context),
              ),
              ElevatedButton(
                child: Text(item == null ? "Thêm" : "Cập nhật"),
                onPressed: () async {
                  if (nameController.text.isNotEmpty) {
                    final data = {
                      "name": nameController.text,
                      "hasQuantity": hasQuantity,
                    };

                    if (item == null) {
                      // Firestore sẽ tự tạo UUID document id
                      await foodtypesRef.add(data);
                    } else {
                      await foodtypesRef.doc(item.id).update(data);
                    }

                    Navigator.pop(context);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
Future<void> _deleteFoodType(String id) async {
  final doc = await FirebaseFirestore.instance
      .collection("foodtypes")
      .doc(id)
      .get();

  final name = doc.data()?["name"] ?? "Không tên";

  // Kiểm tra xem có món nào trong menu đang dùng loại món này không
  final menuSnap = await FirebaseFirestore.instance
      .collection("menu")
      .where("foodtype_id", isEqualTo: id)
      .limit(1)
      .get();

  if (menuSnap.docs.isNotEmpty) {
    // Không được xóa, thông báo hoa mỹ
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '🌟 Loại món "$name" đang được sử dụng trong menu, không thể xóa! Hãy cập nhật hoặc xóa các món liên quan trước khi thử lại.',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 4),
      ),
    );
    return;
  }

  // Nếu không có món nào sử dụng, xóa loại món
  await FirebaseFirestore.instance.collection("foodtypes").doc(id).delete();

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        '✅ Loại món "$name" đã được xóa thành công!',
        style: TextStyle(color: Colors.white),
      ),
      backgroundColor: Colors.green,
      duration: Duration(seconds: 2),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Quản lý loại món")),
      body: StreamBuilder<QuerySnapshot>(
        stream: foodtypesRef.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!.docs;
         return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final data = item.data() as Map<String, dynamic>;

            // Nếu chưa có trường hasQuantity -> gán false và update Firestore
            if (!data.containsKey("hasQuantity")) {
              foodtypesRef.doc(item.id).update({"hasQuantity": false});
              data["hasQuantity"] = false;
            }

            return ListTile(
              title: Text(data["name"] ?? "Không tên"),
              subtitle: Text(
                "Theo số lượng: ${data["hasQuantity"] == true ? "Có" : "Không"}",
              ),
              onTap: () => _showFoodTypeDialog(item: item),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () => _deleteFoodType(item.id),
              ),
            );
          },
        );

        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFoodTypeDialog(),
        child: Icon(Icons.add),
      ),
    );
  }
}