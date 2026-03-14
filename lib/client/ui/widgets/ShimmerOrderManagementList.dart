import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/ui/widgets/ShimmerItem.dart';

class ShimmerOrderManagementList extends StatelessWidget {
  final int itemCount;

  const ShimmerOrderManagementList({super.key, this.itemCount = 6});


  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 2, horizontal: 20),
          child: ListTile(
            title: ShimmerItem(height: 120, width: 200),
            trailing: ShimmerItem(height: 120, width: 120),
          ),
        );
      },
    );
  }
}
