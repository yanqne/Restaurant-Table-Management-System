import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/controllers/UserController.dart';
import 'package:flutter_bookingtable/client/data/models/Food.dart';
import 'package:flutter_bookingtable/client/data/models/MainOrder.dart';
import 'package:flutter_bookingtable/client/data/models/TableStatus.dart';
import 'package:flutter_bookingtable/client/data/repositories/OrderResponsitory.dart';
import 'package:flutter_bookingtable/client/data/repositories/TableResponsitory.dart';
import 'package:get/get.dart';

class OrderController extends GetxController {
  final OrderRepository _repo = OrderRepository();
  final TableRepository _repoTable = TableRepository();

  final UserController _ctrlUser = Get.put(UserController());

  final selectedItems = <String, Map<String, dynamic>>{}.obs;
  final selectedFoodtypeId = Rxn<String>();

  final isSubmitting = false.obs;

  // Stream menu + foodtypes
  Stream<List<Food>> getFoods() => _repo.streamFoods();
  Stream<List<Map<String, dynamic>>> getFoodTypes() => _repo.streamFoodTypes();

  void toggleItem(String id) {
    if (selectedItems.containsKey(id)) {
      selectedItems.remove(id);
    } else {
      selectedItems[id] = {"qty": 1, "note": ""};
    }
  }

  void changeQty(String id, int delta) {
    final current = selectedItems[id]?["qty"] ?? 0;
    final next = current + delta;
    if (next <= 0) {
      selectedItems.remove(id);
    } else {
      selectedItems[id]!["qty"] = next;
      selectedItems.refresh();
    }
  }

  void changeNote(String id, String note) {
    if (selectedItems.containsKey(id)) {
      selectedItems[id]!["note"] = note;
      selectedItems.refresh();
    }
  }

  Future<void> submitOrder(String tableId, List<Food> foods) async {
    if (selectedItems.isEmpty) return;
    if (isSubmitting.value) return; // tránh double click

    isSubmitting.value = true;

    final pendingOrder = await _repo.getPendingOrder(tableId);

    final items = selectedItems.entries.map((e) {
      final food = foods.firstWhereOrNull((f) => f.id == e.key);
      return OrderItem(
        id: e.key + DateTime.now().millisecondsSinceEpoch.toString(),
        foodId: e.key,
        foodName: food?.name ?? "",
        quantity: e.value["qty"],
        price: food?.price ?? 0,
        servicedQuantity: 0,
        note: e.value["note"],
      );
    }).toList();

    final selectedItemsTotalPrice = items.fold<double>(
        0, (sum, item) => sum + item.price * item.quantity);

    if(pendingOrder != null){
      // Trường hơp table có hóa đơn đang pending => update order đó
      final totalPrice = pendingOrder.totalPrice + selectedItemsTotalPrice;

      final orderToUpdate = {
        ...pendingOrder.toMap(),
        "items": FieldValue.arrayUnion(items.map((e) => e.toMap()).toList()),
        "totalPrice": totalPrice,
        "finalPrice": totalPrice,
      };

      await _repo.updateOrder(orderToUpdate["id"], orderToUpdate);
    }else{
    //   Trường hợp table không có hóa đơn đang pending => tạo hóa đơn mới
      await _ctrlUser.loadUser();

      final newOrder = MainOrder(
          tableId: tableId,
          employeeOrderId: _ctrlUser.user.value?.id,
          employeePaymentId: null,
          clientId: null,
          items: items,
          status: "pending",
          totalPrice: selectedItemsTotalPrice,
          discountPrice: 0,
          finalPrice: selectedItemsTotalPrice,
          paymentMethod: "",
      );
      await _repo.addOrder(newOrder);

      await _repoTable.updateStatus(newOrder.tableId, TableStatus.occupied);
    }

    // update menu
    for (final item in items) {
      await _repo.updateMenuAvailableQuantity(item.foodId, item.quantity);
    }

    selectedItems.clear();
    Get.back(result: {
      'isTableHaveOrderPending': true,
    });

    Get.snackbar(
        "Thành công",
        "Đặt món thành công!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    isSubmitting.value = false;
    // isSubmitting.value = true;
    //
    //
    //
    // await _repo.addOrUpdateOrder(tableId, items, totalPrice);
    //
    // // update menu
    // for (final item in items) {
    //   await _repo.updateMenuAvailableQuantity(item.foodId, item.quantity);
    // }
    //
    // selectedItems.clear();
    // Get.back(result: {
    //   'isTableHaveOrderPending': true,
    // });
    //
    // Get.snackbar(
    //   "Thành công",
    //   "Đặt món thành công!",
    //   snackPosition: SnackPosition.BOTTOM,
    //   backgroundColor: Colors.green,
    //   colorText: Colors.white,
    // );
    // isSubmitting.value = false;
  }
}
