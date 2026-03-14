import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bookingtable/client/data/models/Client.dart';

class ClientRepository {
  final _db = FirebaseFirestore.instance;
  final _collection = "clients";

  /// Tạo mới khách hàng
  Future<Client> createClient({
    required String name,
    required String phone,
  }) async {
    final docRef = _db.collection(_collection).doc();

    final client = Client(
      id: docRef.id,
      name: name,
      phone: phone,
      point: 0,
      createdAt: DateTime.now(),
    );

    await docRef.set(client.toJson());
    return client;
  }

  // Công điểm cho khách hàng
  Future<void> addPoint(String clientId, double newPoint)async{
    await _db.collection(_collection).doc(clientId).update({"point": newPoint});
  }

  /// Tìm kiếm khách hàng theo tên hoặc số điện thoại
  Future<List<Client>> searchClientByPhone(String phone) async {
    // final querySnapshot = await _db
    //     .collection(_collection)
    //     .where("name", isGreaterThanOrEqualTo: keyword)
    //     .where("name", isLessThanOrEqualTo: "$keyword\uf8ff")
    //     .get();

    final phoneSnapshot = await _db
        .collection(_collection)
        .where("phone", isGreaterThanOrEqualTo: phone)
        .where("phone", isLessThanOrEqualTo: "$phone\uf8ff")
        .get();

    final allDocs = [...phoneSnapshot.docs];

    // Loại bỏ trùng
    final uniqueDocs = {
      for (var d in allDocs) d.id: d,
    };

    return uniqueDocs.values
        .map((doc) => Client.fromJson(doc.data(), doc.id))
        .toList();
  }
  Future<List<Client>> getClientByPhone(String phone) async {
    // final querySnapshot = await _db
    //     .collection(_collection)
    //     .where("name", isGreaterThanOrEqualTo: keyword)
    //     .where("name", isLessThanOrEqualTo: "$keyword\uf8ff")
    //     .get();

    final phoneSnapshot = await _db
        .collection(_collection)
        .where("phone", isEqualTo: phone)
        .get();

    final allDocs = [...phoneSnapshot.docs];

    // Loại bỏ trùng
    final uniqueDocs = {
      for (var d in allDocs) d.id: d,
    };

    return uniqueDocs.values
        .map((doc) => Client.fromJson(doc.data(), doc.id))
        .toList();
  }
}
