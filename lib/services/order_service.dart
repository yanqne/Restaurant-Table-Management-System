import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_item.dart';
import '../models/order_model.dart';

class OrderService {
  final CollectionReference ordersRef =
      FirebaseFirestore.instance.collection('orders');

  Future<List<OrderModel>> getOrders() async {
    final snapshot = await ordersRef.get();
    return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
  }

  Future<List<OrderItem>> getOrderItems(String orderId) async {
    final doc = await ordersRef.doc(orderId).get();
    final data = doc.data() as Map<String, dynamic>;
    final List items = data['items'] ?? [];
    return items.map((e) => OrderItem.fromMap(e)).toList();
  }
}
