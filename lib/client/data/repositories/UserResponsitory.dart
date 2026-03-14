import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bookingtable/client/data/models/AppUser.dart';

class UserRepository {
  final _col = FirebaseFirestore.instance.collection('employees');

  Future<AppUser?> getById(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.data()!, doc.id);
  }

  Future<AppUser?> getByUId(String uid) async {
    final query = await _col.where('uid', isEqualTo: uid).limit(1).get();
    if (query.docs.isEmpty) return null;
    final doc = query.docs.first;
    return AppUser.fromMap(doc.data(), doc.id);
  }

  Future<void> updateProfile(String id, {required String name, String? avatarUrl}) {
    return _col.doc(id).set({
      'name': name,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    }, SetOptions(merge: true));
  }
  Future<void> updateProfileByUID(
      String uid,
      {
        required String name,
        required String address,
        String? avatarUrl}
      ) async {
    final query = await _col.where('uid', isEqualTo: uid).limit(1).get();
    if (query.docs.isEmpty) return;

    final docId = query.docs.first.id;
    await _col.doc(docId).set({
      'name': name,
      'address': address,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    }, SetOptions(merge: true));
  }
}
