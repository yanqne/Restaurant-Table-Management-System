import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminMenuPage extends StatefulWidget {
  @override
  _AdminMenuPageState createState() => _AdminMenuPageState();
}

class _AdminMenuPageState extends State<AdminMenuPage> {
  final ImagePicker _picker = ImagePicker();
  String? pickedImagePath;
  
  /// Firestore reference
  final CollectionReference menuRef =
      FirebaseFirestore.instance.collection("menu");
  final CollectionReference foodtypesRef =
      FirebaseFirestore.instance.collection("foodtypes");

  String _menuStatusVi(dynamic status) {
    switch (status) {
      case 'available':
        return 'Còn hàng';
      case 'soldout':
        return 'Hết hàng';
      default:
        return status?.toString() ?? '';
    }
  }
  @override
  void initState() {
    super.initState();

    // Lắng nghe thay đổi của menu
    menuRef.snapshots().listen((snapshot) {
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;

        if (data.containsKey("availableQuantity")) {
          final int qty = data["availableQuantity"] ?? 0;
          final String newStatus = (qty <= 0) ? "soldout" : "available";

          if (data["status"] != newStatus) {
            menuRef.doc(doc.id).update({"status": newStatus});
          }
        }
      }
    });
  }
  Future<void> _showMenuDialog({DocumentSnapshot? item}) async {
  final nameController = TextEditingController(text: item?["name"] ?? "");
  final priceController = TextEditingController(text: item != null ? item["price"].toString() : "");
  final qtyController = TextEditingController(
      text: item != null && item.data().toString().contains("availableQuantity") 
          ? item["availableQuantity"].toString() 
          : "");

  String status = item?["status"] ?? "available";
  String? selectedFoodType = item?["foodtype_id"];
  bool hasQuantity = false;
  String? errorMessage;
  String? localPickedImagePath = item?["image"];

  // Nếu có foodtype sẵn (chỉnh sửa), fetch hasQuantity
  if (selectedFoodType != null) {
    final foodtypeDoc = await foodtypesRef.doc(selectedFoodType).get();
    if (foodtypeDoc.exists) {
      hasQuantity = (foodtypeDoc.data() as Map<String, dynamic>)["hasQuantity"] ?? false;
    }
  }

  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          title: Text(item == null ? "Thêm món ăn" : "Chỉnh sửa món ăn"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ảnh món
              GestureDetector(
                onTap: () async {
                  final picked = await _picker.pickImage(source: ImageSource.gallery);
                  if (picked != null) {
                    setDialogState(() => localPickedImagePath = picked.path);
                  }
                },
                child: Builder(
                  builder: (context) {
                    ImageProvider? imageProvider;
                    if (localPickedImagePath != null && localPickedImagePath!.isNotEmpty) {
                      if (localPickedImagePath!.startsWith("http")) {
                        imageProvider = NetworkImage(localPickedImagePath!);
                      } else {
                        imageProvider = FileImage(File(localPickedImagePath!));
                      }
                    }

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: 46,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: imageProvider,
                          child: imageProvider == null
                              ? const Icon(Icons.camera_alt, size: 40, color: Colors.grey)
                              : null,
                        ),
                        Positioned(
                          right: -4,
                          bottom: -4,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF00B4DB),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.18),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3)),
                              ],
                            ),
                            padding: const EdgeInsets.all(6),
                            child: const Icon(Icons.edit, size: 16, color: Colors.white),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: "Tên món",
                    prefixIcon: const Icon(Icons.fastfood_outlined),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.02),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  decoration: InputDecoration(
                    labelText: "Giá",
                    prefixIcon: const Icon(Icons.attach_money_rounded),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.02),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[1-9][0-9]*')),
                  ],
                ),
                if (hasQuantity) const SizedBox(height: 12),
                if (hasQuantity)
                  TextField(
                    controller: qtyController,
                    decoration: InputDecoration(
                      labelText: "Số lượng",
                      prefixIcon: const Icon(Icons.inventory_2_outlined),
                      filled: true,
                      fillColor: Colors.black.withOpacity(0.02),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[1-9][0-9]*')),
                    ],
                  ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: InputDecoration(
                    labelText: "Trạng thái",
                    prefixIcon: const Icon(Icons.flag_outlined),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.02),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  items: const [
                    DropdownMenuItem(value: "available", child: Text("Còn hàng")),
                    DropdownMenuItem(value: "soldout", child: Text("Hết hàng")),
                  ],
                  onChanged: (val) {
                    if (val != null) setDialogState(() => status = val);
                  },
                ),
                const SizedBox(height: 12),
                StreamBuilder<QuerySnapshot>(
                  stream: foodtypesRef.snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return CircularProgressIndicator();
                    final foodtypes = snapshot.data!.docs;
                    return DropdownButtonFormField<String>(
                      value: selectedFoodType,
                      decoration: InputDecoration(
                        labelText: "Loại món",
                        prefixIcon: const Icon(Icons.category_outlined),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.02),
                        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      items: foodtypes.map((doc) {
                        return DropdownMenuItem(
                          value: doc.id,
                          child: Text(doc["name"] ?? doc.id),
                        );
                      }).toList(),
                      onChanged: (val) async {
                        if (val != null) {
                          selectedFoodType = val;
                          final ftDoc = await foodtypesRef.doc(val).get();
                          final ftData = ftDoc.data() as Map<String, dynamic>? ?? {};
                          setDialogState(() {
                            hasQuantity = ftData["hasQuantity"] ?? false;
                          });
                        }
                      },
                    );
                  },
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(errorMessage!, style: const TextStyle(color: Colors.red)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00B4DB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(item == null ? "Thêm" : "Cập nhật"),
              onPressed: () async {
                final name = nameController.text.trim();
                final price = int.tryParse(priceController.text) ?? 0;
                final qty = int.tryParse(qtyController.text) ?? 0;

                // Validate
                if (name.isEmpty) { setDialogState(() => errorMessage = "Tên món không được để trống"); return; }
                if (price <= 0) { setDialogState(() => errorMessage = "Giá tiền phải lớn hơn 0"); return; }
                if (selectedFoodType == null) { setDialogState(() => errorMessage = "Vui lòng chọn loại món"); return; }
                if (hasQuantity && qty <= 0) { setDialogState(() => errorMessage = "Số lượng phải lớn hơn 0"); return; }
                
                final data = {
                  "name": name,
                  "price": price,
                  "foodtype_id": selectedFoodType,
                  "image": localPickedImagePath,
                  "status": hasQuantity ? (qty <= 0 ? "soldout" : "available") : status,
                  if (hasQuantity) "availableQuantity": qty,
                };

                if (item == null) {
                  await menuRef.add(data);
                } else {
                  await menuRef.doc(item.id).update(data);
                }

                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    ),
  );
}


  Future<void> _deleteMenuItem(String id) async {
    await menuRef.doc(id).delete();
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
        stream: menuRef.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!.docs;
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: _MenuItemAvatar(image: item["image"]),
                  title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: FutureBuilder<DocumentSnapshot>(
                  future: foodtypesRef.doc(item["foodtype_id"]).get(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Text("Đang tải...");
                    }
                    if (snapshot.hasError) {
                      return const Text("Lỗi khi tải loại món");
                    }

                    final foodtype = snapshot.data!;
                    final hasQuantity =
                        (foodtype.data() as Map<String, dynamic>)["hasQuantity"] ?? false;
                    final foodtypeName =
                        (foodtype.data() as Map<String, dynamic>)["name"] ??
                            item["foodtype_id"];

                    // Subtitle
                    String subtitle = "Loại: $foodtypeName";
                    if (hasQuantity) {
                      subtitle +=
                          " • SL: ${item.data().toString().contains("availableQuantity") ? item["availableQuantity"] : 0}";
                    }
                    subtitle += " • Trạng thái: ${_menuStatusVi(item["status"])}";

                    return Text(subtitle);
                  },
                ),
                onTap: () => _showMenuDialog(item: item),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteMenuItem(item.id),
                ),
              ),
              );
            },
          );
        },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMenuDialog(),
        backgroundColor: const Color(0xFF00B4DB),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _MenuItemAvatar extends StatelessWidget {
  final String? image;
  const _MenuItemAvatar({required this.image});

  @override
  Widget build(BuildContext context) {
    if (image == null || image!.isEmpty) {
      return const CircleAvatar(child: Icon(Icons.fastfood));
    }
    final String path = image!;
    if (path.startsWith('http')) {
      return CircleAvatar(backgroundImage: NetworkImage(path));
    }
    try {
      final file = File(path);
      if (file.existsSync()) {
        return CircleAvatar(backgroundImage: FileImage(file));
      }
    } catch (_) {}
    return const CircleAvatar(child: Icon(Icons.fastfood));
  }
}
