import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/ui/widgets/ShimmerItem.dart';

class ShimmerOrderList extends StatelessWidget {
  final int itemCount;

  const ShimmerOrderList({super.key, this.itemCount = 6});


  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 2, horizontal: 0),
          child: ListTile(
            leading: ShimmerItem(height: 40,width: 40),
            title: ShimmerItem(height: 40,width: 40),
            trailing: ShimmerItem(height: 40,width: 40),
          ),
        );
      },
    );
  }
}
