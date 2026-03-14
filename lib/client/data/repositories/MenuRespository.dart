import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bookingtable/client/data/models/Food.dart';

class MenuRepository{
  final _col = FirebaseFirestore.instance.collection('menu');

  Future<Food?> getById (String id) async{
    try {
      final docSnapshot = await _col.doc(id).get();

      if (docSnapshot.exists) {
        return Food.fromFirestore(docSnapshot.data()!, docSnapshot.id);
      } else {
        return null;
      }
    } catch (e) {
      print("Lỗi khi lấy order: $e");
      return null;
    }
  }
}