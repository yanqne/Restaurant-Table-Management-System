import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/ui/widgets/ShimmerItem.dart';

class ShimmerTableGrid extends StatelessWidget {
  final int itemCount;
  const ShimmerTableGrid({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: List.generate(itemCount, (index) => const ShimmerItem(height: 80, width: 120, borderRadius: 8,)),
      ),
    );
  }
}
