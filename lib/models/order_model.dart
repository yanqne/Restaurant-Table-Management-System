import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel  {
  final String id;
  final String tableId;
  final String paymentMethod;
  final DateTime createdAt;
  final DateTime? paymentTime;
  final double totalPrice;
  final double finalPrice;
  final String status;

  OrderModel ({
    required this.id,
    required this.tableId,
    required this.paymentMethod,
    required this.createdAt,
    required this.paymentTime,
    required this.totalPrice,
    required this.finalPrice,
    required this.status,
  });

  factory OrderModel .fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel (
      id: doc.id,
      tableId: data['tableId'] ?? '',
      paymentMethod: data['paymentMethod'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      paymentTime: data['paymentTime'] != null
          ? (data['paymentTime'] as Timestamp).toDate()
          : null,
      totalPrice: (data['totalPrice'] ?? 0).toDouble(),
      finalPrice: (data['finalPrice'] ?? 0).toDouble(),
      status: data['status'] ?? '',
    );
  }
}
