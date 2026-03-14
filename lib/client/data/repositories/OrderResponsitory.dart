import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/data/models/MainOrder.dart';
import 'package:flutter_bookingtable/client/data/models/Payment.dart';
import 'package:get/get.dart';

import '../models/Food.dart';

class OrderRepository {
  final _db = FirebaseFirestore.instance;

  Stream<List<Food>> streamFoods() {
    return _db.collection("menu").snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Food.fromFirestore(doc.data(), doc.id)).toList());
  }

  Stream<List<Map<String, dynamic>>> streamFoodTypes() {
    return _db.collection("foodtypes").snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => {"id": doc.id, ...doc.data()}).toList());
  }

  Stream<List<MainOrder>> streamOrdersByTable(String tableId) {
    return _db
        .collection("orders")
        .where("tableId", isEqualTo: tableId)
        .where("status", isEqualTo: "pending")
        .orderBy("createdAt", descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((d) => MainOrder.fromMap(d.id, d.data())).toList());
  }

  Future<bool> checkTableIsHaveOrderPending(String tableId) async {
    final existing = await getPendingOrder(tableId);
    if(existing != null) {
      return true;
    }else {
      return false;
    }
  }

  Future<void> updateItemQuantity(
      String orderId, String itemId, int newQuantity) async {
    final ref = _db.collection("orders").doc(orderId);
    final snapshot = await ref.get();

    if (!snapshot.exists) return;

    // Lấy danh sách items hiện tại
    List<dynamic> currentItems = List.from(snapshot["items"] ?? []);

    // Tìm item cần update theo id
    final index = currentItems.indexWhere((item) => item["id"] == itemId);

    if (index != -1) {
      // Copy item cũ
      final updatedItem = Map<String, dynamic>.from(currentItems[index]);
      final String foodId = (updatedItem["foodId"] ?? '').toString();
      final int oldQuantity = (updatedItem["quantity"] ?? 0) as int;
      final int servicedQuantity = (updatedItem["servicedQuantity"] ?? 0) as int;

      // Không được giảm xuống dưới số đã phục vụ
      final int clampedNewQty = newQuantity < servicedQuantity ? servicedQuantity : newQuantity;
      updatedItem["quantity"] = clampedNewQty;

      // Cập nhật lại mảng
      currentItems[index] = updatedItem;

      // Ghi lại Firestore trước
      await ref.update({"items": currentItems});

      // Điều chỉnh tồn kho nếu có availableQuantity
      final int delta = clampedNewQty - oldQuantity; // >0: tăng order -> giảm kho; <0: giảm order -> tăng kho
      if (delta != 0 && foodId.isNotEmpty) {
        final menuRef = _db.collection("menu").doc(foodId);
        final menuSnap = await menuRef.get();
        if (menuSnap.exists) {
          final data = menuSnap.data() as Map<String, dynamic>;
          final hasAvailable = data.containsKey("availableQuantity") && data["availableQuantity"] != null;
          if (hasAvailable) {
            await menuRef.update({
              "availableQuantity": FieldValue.increment(-delta),
            });
          }
        }
      }
    }
  }

  Future<void> updateServicedQuantity(
      String orderId, String itemId, int newServicedQuantity) async {
    final ref = _db.collection("orders").doc(orderId);
    final snapshot = await ref.get();

    if (!snapshot.exists) return;

    // Lấy danh sách items hiện tại
    List<dynamic> currentItems = List.from(snapshot["items"] ?? []);

    // Tìm item cần update theo id
    final index = currentItems.indexWhere((item) => item["id"] == itemId);

    if (index != -1) {
      // Copy item cũ và gán servicedQuantity mới
      final updatedItem = Map<String, dynamic>.from(currentItems[index]);
      updatedItem["servicedQuantity"] = newServicedQuantity;

      // Cập nhật lại mảng
      currentItems[index] = updatedItem;

      // Ghi lại Firestore
      await ref.update({"items": currentItems});
    }
  }

  Future<void> deleteItem(String orderId, String itemId) async {
    final ref = _db.collection("orders").doc(orderId);
    final snapshot = await ref.get();

    if (!snapshot.exists) return;

    // Lấy danh sách items hiện tại
    List<dynamic> currentItems = List.from(snapshot["items"] ?? []);

    // Tìm item chuẩn bị xóa để biết thông tin hoàn kho
    final index = currentItems.indexWhere((item) => item["id"] == itemId);
    if (index == -1) return;

    final Map<String, dynamic> removedItem = Map<String, dynamic>.from(currentItems[index]);
    final String foodId = (removedItem["foodId"] ?? '').toString();
    final int quantity = (removedItem["quantity"] ?? 0) as int;
    final int servicedQuantity = (removedItem["servicedQuantity"] ?? 0) as int;
    final int restockQty = (quantity - servicedQuantity).clamp(0, 1 << 31);

    // Xóa item
    currentItems.removeAt(index);
    await ref.update({
      "items": currentItems,
    });

    // Hoàn kho cho món có quản lý số lượng (chỉ khi còn phần chưa phục vụ)
    if (restockQty > 0 && foodId.isNotEmpty) {
      final menuRef = _db.collection("menu").doc(foodId);
      final menuSnap = await menuRef.get();
      if (menuSnap.exists) {
        final menuData = menuSnap.data() as Map<String, dynamic>;
        final hasAvailable = menuData.containsKey("availableQuantity") && menuData["availableQuantity"] != null;
        if (hasAvailable) {
          await menuRef.update({
            "availableQuantity": FieldValue.increment(restockQty),
          });
        }
      }
    }
  }

  Future<MainOrder?> getPendingOrder(String tableId) async {
    final existing = await _db
        .collection("orders")
        .where("tableId", isEqualTo: tableId)
        .where("status", isEqualTo: "pending")
        .orderBy("createdAt", descending: true)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      final doc = existing.docs.first;
      return MainOrder.fromFirestore(doc.data(), doc.id);
    }
    return null;
  }

  Future<MainOrder?> getOrderById(String orderId) async{
    try {
      final docSnapshot =
      await _db.collection("orders").doc(orderId).get();

      if (docSnapshot.exists) {
        return MainOrder.fromMap(docSnapshot.id, docSnapshot.data()!);
      } else {
        return null;
      }
    } catch (e) {
      print("Lỗi khi lấy order: $e");
      return null;
    }
  }

  // Future<void> addOrUpdateOrder(String tableId, List<OrderItem> items, double totalPrice) async {
  //   // Lấy Order có id món ăn và status = "pending"
  //   final existing = await _db
  //       .collection("orders")
  //       .where("tableId", isEqualTo: tableId)
  //       .where("status", isEqualTo: "pending")
  //       .orderBy("createdAt", descending: true)
  //       .limit(1)
  //       .get();
  //
  //   if (existing.docs.isNotEmpty) {
  //     // Trường hợp có hóa đơn đang "pending" => update trong hóa đơn đó
  //     final orderDoc = existing.docs.first;
  //     double dataTotalPrice = ((orderDoc.data()["totalPrice"] ?? 0) as num).toDouble() + totalPrice;
  //     double dataDiscountPrice = ((orderDoc.data()["discountPrice"] ?? 0) as num).toDouble();
  //     double dataFinalPrice = dataTotalPrice - dataDiscountPrice;
  //
  //     await _db.collection("orders").doc(orderDoc.id).update({
  //       "items": FieldValue.arrayUnion(items.map((e) => e.toMap()).toList()),
  //       "totalPrice": dataTotalPrice,
  //       "discountPrice": dataDiscountPrice,
  //       "finalPrice": dataFinalPrice
  //     });
  //   } else {
  //     // Trường hợp chưa có hóa đơn đang "pending" => tạo một hóa đơn "pending mới"
  //     await _db.collection("orders").add({
  //       "tableId": tableId,
  //       "employeeOrderId": tableId,
  //       "items": items.map((e) => e.toMap()).toList(),
  //       "createdAt": FieldValue.serverTimestamp(),
  //       "status": "pending",
  //       "totalPrice": totalPrice,
  //       "discountPrice": 0,
  //       "finalPrice": totalPrice - 0,
  //       "paymentMethod": "",
  //       "paymentTime": FieldValue.serverTimestamp(),
  //     });
  //
  //     await _db.collection("tables").doc(tableId).update({
  //       "status": "occupied",
  //     });
  //   }
  // }

  Future<void> addOrder(MainOrder order) async {
    final data = {
      ...order.toMap(),
      "createdAt": FieldValue.serverTimestamp(),
      "paymentTime": null,
    };
    data.remove("id");
    await _db.collection("orders").add(data);

    // await _db.collection("orders").add({
    //   "tableId": tableId,
    //   "employeeOrderId": tableId,
    //   "tableId": tableId,
    //   "tableId": tableId,
    //   "items": items.map((e) => e.toMap()).toList(),
    //   "createdAt": FieldValue.serverTimestamp(),
    //   "status": "pending",
    //   "totalPrice": totalPrice,
    //   "discountPrice": 0,
    //   "finalPrice": totalPrice - 0,
    //   "paymentMethod": "",
    //   "paymentTime": FieldValue.serverTimestamp(),
    // });
  }

  Future<void> updateOrder(String orderId, Map<String,dynamic> data) async{
    await _db.collection("orders").doc(orderId).update(data);
  }

  Future<void> updateOrderToPaid(MainOrder order) async {
    final data = {
      ...order.toMap(),
      "paymentTime": FieldValue.serverTimestamp(),
    };

    await _db.collection("orders").doc(order.id).update(data);
  }

  Future<void> updateMenuAvailableQuantity(String foodId, int qty) async {
    final doc = await _db.collection("menu").doc(foodId).get();
    if (!doc.exists) return;

    final data = doc.data()!;
    final currentAvailable = data["availableQuantity"] ?? null;

    if(currentAvailable != null){
      final newAvailable = (currentAvailable - qty).clamp(0, double.infinity).toInt();

      await _db.collection("menu").doc(foodId).update({
        "availableQuantity": newAvailable,
        "status": newAvailable == 0 ? "disable" : data["status"],
      });
    }

  }

  Future<void> checkoutOrder(Payment payment) async {
    try {
      final orderRef = _db.collection("orders").doc(payment.orderId);
      final orderSnap = await orderRef.get();

      if (!orderSnap.exists) {
        throw Exception("Order không tồn tại");
      }

      final orderData = orderSnap.data()!;
      if (orderData["status"] != "pending") {
        Get.back();

        Get.snackbar(
          "Cảnh báo",
          "Hóa đơn đã được thanh toán trước đó!",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.orange,
          colorText: Colors.orange,
        );
        throw Exception("Order đã thanh toán hoặc không hợp lệ");
      }

      final double finalPrice = (orderData["finalPrice"] ?? 0).toDouble();

      // 🔹 Cập nhật order -> đã thanh toán
      await orderRef.update({
        "employeePaymentId": payment.employeeId,
        "clientId": payment.clientId,
        "status": "paid",
        "paymentMethod": payment.paymentMethod,
        "paymentTime": FieldValue.serverTimestamp(),
      });

      // 🔹 Tạo bản ghi trong collection Payments
      final dataPayment = payment.toMap();
      dataPayment.remove("id");
      await _db.collection("payments").add(dataPayment);
      // await _db.collection("payments").add({
      //   "orderId": orderId,
      //   "amountPaid": amountPaid,
      //   "totalAmount": totalAmount,
      //   "changeAmount": changeAmount,
      //   "paymentMethod": paymentMethod,
      //   "transactionCode": transactionCode,
      //   "createdAt": FieldValue.serverTimestamp(),
      // });

      print("Thanh toán thành công cho order ${payment.orderId}, số tiền $finalPrice");
    } catch (e) {
      print("Lỗi khi checkout order: $e");
      rethrow;
    }
  }
}
