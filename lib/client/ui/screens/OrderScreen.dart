import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/data/models/Table.dart';
import 'package:flutter_bookingtable/client/data/models/Food.dart';
import 'package:flutter_bookingtable/client/ui/widgets/FoodTitle.dart';
import 'package:flutter_bookingtable/client/ui/widgets/FoodTypeFilter.dart';
import 'package:flutter_bookingtable/client/ui/widgets/OrderBottomBar.dart';
import 'package:flutter_bookingtable/client/ui/widgets/ShimmerOrderList.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../controllers/OrderController.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final table = Get.arguments as RestaurantTable;
    final ctrl = Get.put(OrderController());

    final currencyFormatter = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: Text("Gọi món • Bàn ${table.tableNumber}")),
      body: Stack(
        children: [
          Column(
            children: [
              // 🔹 Thanh filter loại món ăn
              Obx(() => FoodTypeFilter(
                selectedFoodtypeId: ctrl.selectedFoodtypeId.value,
                onSelected: (id) => ctrl.selectedFoodtypeId.value = id,
              )),

              // 🔹 Danh sách + Bottom bar
              Expanded(
                child: StreamBuilder<List<Food>>(
                  stream: ctrl.getFoods(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const ShimmerOrderList();
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text("Chưa có món ăn nào"));
                    }

                    // 🔹 Lọc & render danh sách món ăn theo filter
                    return Obx(() {
                      var foods = snapshot.data!;

                      // lọc theo foodtype_id
                      if (ctrl.selectedFoodtypeId.value != null) {
                        foods = foods
                            .where((f) =>
                        f.foodtypeId == ctrl.selectedFoodtypeId.value)
                            .toList();
                      }

                      // sắp xếp: available trước
                      foods.sort((a, b) {
                        if (a.status == "available" && b.status != "available") {
                          return -1;
                        }
                        if (a.status != "available" && b.status == "available") {
                          return 1;
                        }
                        return 0;
                      });

                      if (foods.isEmpty) {
                        return const Center(child: Text("Không có món hợp lệ"));
                      }

                      // 🔹 Layout chính
                      return Column(
                        children: [
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.all(12),
                              itemCount: foods.length,
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final food = foods[index];
                                return FoodTile(
                                  id: food.id,
                                  data: food.toMap(),
                                  selectedItems: ctrl.selectedItems,
                                  formatter: currencyFormatter,
                                  changeQty: ctrl.changeQty,
                                  toggleItem: ctrl.toggleItem,
                                  changeNote: ctrl.changeNote,
                                );
                              },
                            ),
                          ),

                          // 🔹 Bottom Bar
                          OrderBottomBar(
                            totalItems: ctrl.selectedItems.values.fold<int>(
                              0,
                                  (a, b) => a + (b["qty"] as int? ?? 0),
                            ),
                            totalPrice: ctrl.selectedItems.entries.fold<double>(
                              0,
                                  (sum, e) {
                                final food =
                                foods.firstWhereOrNull((f) => f.id == e.key);
                                return sum +
                                    (food?.price ?? 0) *
                                        (e.value["qty"] as int? ?? 0);
                              },
                            ),
                            formatter: currencyFormatter,
                            onReset: ctrl.selectedItems.clear,
                            onSubmit: () async => await ctrl.submitOrder(table.id, foods),
                          ),
                        ],
                      );
                    });
                  },
                ),
              ),
            ],
          ),
          // 🔹 Overlay loading
          Obx(() {
            if (ctrl.isSubmitting.value) {
              return Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      )
    );
  }
}
