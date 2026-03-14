import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class FoodTile extends StatelessWidget {
  final String id;
  final Map<String, dynamic> data;
  final RxMap<String, Map<String, dynamic>> selectedItems;
  final NumberFormat formatter;
  final void Function(String, int) changeQty;
  final void Function(String id) toggleItem;
  final void Function(String, String) changeNote;

  const FoodTile({
    super.key,
    required this.id,
    required this.data,
    required this.selectedItems,
    required this.formatter,
    required this.changeQty,
    required this.toggleItem,
    required this.changeNote,
  });

  @override
  Widget build(BuildContext context) {
    final name = data["name"] ?? "Không tên";
    final price = (data["price"] ?? 0).toDouble();
    // final placeHolderImg = "https://placehold.co/56x56.png?text=Image";
    final image = data["image"];
    final availableQuantity = data["availableQuantity"];
    final status = data["status"];

    print(image);

    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child:
        _MenuItemAvatar(image: image)
        // Image.network(
        //     image ?? placeHolderImg,
        //     width: 56,
        //     height: 56,
        //     fit: BoxFit.cover,
        //     errorBuilder: (context, error, stackTrace) {
        //       // fallback nếu ảnh load thất bại
        //       return Image.network(
        //         placeHolderImg, // ảnh mặc định
        //         width: 56,
        //         height: 56,
        //         fit: BoxFit.cover,
        //       );
        //     },
        // ),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Obx(() {
        final item = selectedItems[id];
        final qty = item?["qty"] ?? 0;
        final selected = qty > 0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Giá: ${formatter.format(price)}"),
            if (availableQuantity != null) ...[
              const SizedBox(height: 4),
              Text("Còn: $availableQuantity")
            ],
            if (selected) ...[
              const SizedBox(height: 4),
              TextField(
                decoration: const InputDecoration(
                  hintText: "Ghi chú",
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                ),
                onChanged: (val) => changeNote(id, val),
              ),
            ]
          ],
        );
      }),
      trailing: Obx(() {
        final item = selectedItems[id];
        final qty = item?["qty"] ?? 0;
        final selected = qty > 0;

        if (status == "disable" || (availableQuantity != null && availableQuantity == 0)) {
          return const Text("Đã Hết", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 14));
        }

        if (selected) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => changeQty(id, -1)
              ),
              Text(qty.toString(), style: const TextStyle(fontSize: 16)),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: (availableQuantity == null || qty < availableQuantity) ? () => changeQty(id, 1) : null,
              ),
            ],
          );
        } else {
          return IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => toggleItem(id));
        }
      }),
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