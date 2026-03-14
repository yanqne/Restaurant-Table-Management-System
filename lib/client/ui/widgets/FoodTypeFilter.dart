import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FoodTypeFilter extends StatelessWidget {
  final String? selectedFoodtypeId;
  final ValueChanged<String?> onSelected;

  const FoodTypeFilter({
    super.key,
    required this.selectedFoodtypeId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection("foodtypes").snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Hiển thị loading shimmer/gạch ngang
          return const Padding(
            padding: EdgeInsets.all(8),
            child: SizedBox(
              height: 40,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Text("Không có loại món ăn"),
          );
        }

        final foodtypes = snapshot.data!.docs;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text("Tất cả"),
                selected: selectedFoodtypeId == null,
                onSelected: (_) => onSelected(null),
              ),
              const SizedBox(width: 8),
              ...foodtypes.map((ft) {
                final id = ft.id;
                final data = ft.data();
                final name = data["name"] as String? ?? "Không tên";

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(name),
                    selected: selectedFoodtypeId == id,
                    onSelected: (_) => onSelected(id),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
