import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bookingtable/client/data/models/Table.dart';
import 'package:flutter_bookingtable/client/data/models/TableStatus.dart';
import 'package:flutter_bookingtable/client/data/repositories/OrderResponsitory.dart';

class TableRepository {
  final _db = FirebaseFirestore.instance;
  final _col = FirebaseFirestore.instance.collection('tables');
  final _repoOrder = OrderRepository();

  /// 🔹 Lấy dữ liệu 1 bàn theo id
  Future<RestaurantTable?> getTableById(String tableId) async {
    try {
      final doc = await _col.doc(tableId).get();
      if (doc.exists && doc.data() != null) {
        return RestaurantTable.fromMap(doc.data()!, doc.id);
      }
      return null; // nếu không tồn tại
    } catch (e) {
      print("❌ Lỗi khi lấy bàn theo id: $e");
      return null;
    }
  }

  Stream<List<RestaurantTable>> streamByFloor(int floor) {
    return _col.where('floor', isEqualTo: floor).snapshots().map(
          (snap) => snap.docs.map((d) => RestaurantTable.fromMap(d.data(), d.id)).toList(),
    );
  }

  Future<void> updateStatus(String id, TableStatus status) {
    return _col.doc(id).update({'status': statusToKeyString(status)});
  }

  /// 🔹 Merge: bàn chính giữ mergedWith (full data), bàn khác đổi status=merged
  Future<List<Map<String, dynamic>>?> mergeTables(String mainTableId, List<String> otherTableIds) async {
    if (otherTableIds.isEmpty) {
      throw Exception("Cần chọn ít nhất 1 bàn để merge");
    }

    final result = await FirebaseFirestore.instance.runTransaction((trx) async {
      final mainRef = _col.doc(mainTableId);
      final mainDoc = await trx.get(mainRef);

      if (!mainDoc.exists) throw Exception("Bàn chính không tồn tại");
      // if (mainDoc['status'] != 'available') {
      //   throw Exception("Bàn chính không ở trạng thái available");
      // }

      final mergedWith = (mainDoc.data()?['mergedWith'] as List<dynamic>?)
          ?.map((e) => Map<String, dynamic>.from(e))
          .toList()
          ?? [];
      final List<DocumentReference> otherRefs = [];

      // Lấy dữ liệu chi tiết của các bàn còn lại
      // --- Bước 1: Đọc toàn bộ dữ liệu ---
      for (final id in otherTableIds) {
        final otherRef = _col.doc(id);
        final otherDoc = await trx.get(otherRef);

        if (!otherDoc.exists) throw Exception("Bàn $id không tồn tại");
        if (otherDoc['status'] != 'available') {
          throw Exception("Bàn $id không ở trạng thái available");
        }

        final otherData = otherDoc.data()!;
        mergedWith.add({
          "id": id,
          "tableNumber": otherData["tableNumber"],
          "floor": otherData["floor"],
          "status": "merged",
          "seats": otherData["seats"] ?? 0,
        });

        otherRefs.add(otherRef);
      }

      // --- Bước 2: Thực hiện update ---
      for (final ref in otherRefs) {
        trx.update(ref, 
            {
              "status": "merged"
            }
        );
      }

      // Cập nhật bàn chính với danh sách mergedWith
      trx.update(mainRef, {
        "mergedWith": FieldValue.arrayUnion([...mergedWith]),
        "status": statusToKeyString(TableStatus.occupied)
      });

      return mergedWith;
    });

    return result;
  }

  /// 🔹 Split: bỏ một hoặc nhiều bàn khỏi mergedWith → đổi về available
  Future<List<Map<String, dynamic>>?> splitTable(String mainTableId, List<String> targetIds) async {
    if (targetIds.isEmpty) return null;

    final mainRef = _col.doc(mainTableId);

    final result = await FirebaseFirestore.instance.runTransaction((trx) async {
      final mainDoc = await trx.get(mainRef);

      if (!mainDoc.exists) throw Exception("Bàn chính không tồn tại");

      final raw = mainDoc.data()?["mergedWith"] ?? [];
      final mergedWith = (raw as List)
          .whereType<Map>() // chỉ nhận phần tử là Map
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      // Lọc bỏ các bàn cần split
      final remaining = mergedWith.where((item) {
        final itemId = item["id"];
        return itemId != null && !targetIds.contains(itemId);
      }).toList();

      // Cập nhật bàn chính
      final updateData = {"mergedWith": remaining};
      print("===== Bắt đầu update mergedWith");
      trx.update(mainRef, updateData);
      print("===== Update mergedWith xong");

      // Các bàn tách ra: đổi lại thành "available"
      for (final id in targetIds) {
        final targetRef = _col.doc(id);

        // final targetDoc = await trx.get(targetRef);
        // if (targetDoc.exists) {

        trx.update(targetRef, {"status": "available"});

        // }
      }
      return remaining;
    });
    return result;
  }

  Future<void> moveFloor(String id, int newFloor) {
    return _col.doc(id).update({'floor': newFloor});
  }

  Future<void> moveTable(String tableOldId, String tableNewId) async {
    // ORDERS: tìm order có tableId = tableOldId & status = "pending"
    // đổi tableId của order đó thành tableNewId
    // TABLES: đổi status của tableNewId => "Occi.." | của tableOldId => "avail..."

    // ORDERS: tìm order có tableId = tableOldId & status = "pending"
    final orderOfTableInPending = await _db
        .collection("orders")
        .where("tableId", isEqualTo: tableOldId)
        .where("status", isEqualTo: "pending")
        .orderBy("createdAt", descending: true)
        .limit(1)
        .get();

    if (orderOfTableInPending.docs.isNotEmpty) {
      final orderDoc = orderOfTableInPending.docs.first;

      // ORDERS: đổi tableId của order đó thành tableNewId
      await _db.collection("orders").doc(orderDoc.id).update({
        "tableId": tableNewId,
      });

      // TABLES: cập nhật trạng thái bàn
      await _db.collection("tables").doc(tableNewId).update({
        "status": "occupied", // bàn mới đã có khách
      });

      await _db.collection("tables").doc(tableOldId).update({
        "status": "available", // bàn cũ trống
      });
    } else {
      // Không tìm thấy order pending của bàn cũ
      throw Exception("Không tìm thấy order pending của bàn $tableOldId");
    }

  }
}

class FloorRepository{
  final _db = FirebaseFirestore.instance;

  Stream<List<Floor>> streamFloors() {
    return _db.collection("floors").snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Floor.fromFirestore(doc.data(), doc.id)).toList());
  }
}