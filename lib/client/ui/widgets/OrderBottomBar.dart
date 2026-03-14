import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderBottomBar extends StatelessWidget {
  final int totalItems;
  final double totalPrice;
  final NumberFormat formatter;
  final Function onReset;
  final Function onSubmit;

  const OrderBottomBar({
    super.key,
    required this.totalItems,
    required this.totalPrice,
    required this.formatter,
    required this.onReset,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
      child: Row(
        children: [
          Expanded(child: Text("Đã chọn: $totalItems món — ${formatter.format(totalPrice)}")),
          Column(
            children: [
              ElevatedButton.icon(
                onPressed: totalItems == 0 ? null : () => onReset(),
                icon: const Icon(Icons.lock_reset),
                label: const Text("Xóa chọn"),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: totalItems == 0 ? null : () => onSubmit(),
                icon: const Icon(Icons.check),
                label: const Text("Xác nhận", style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            ],
          )
        ],
      ),
    );
  }
}
