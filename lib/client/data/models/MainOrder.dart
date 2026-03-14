import 'package:cloud_firestore/cloud_firestore.dart';

class MainOrder {
  final String? id;
  final String tableId;
  final String? employeeOrderId;
  final String? employeePaymentId;
  final String? clientId;
  final List<OrderItem> items; // Đồ ăn order
  final String status;
  final double totalPrice;
  final double discountPrice;
  final double finalPrice;
  final String paymentMethod;
  final DateTime? paymentTime;
  final DateTime? createdAt;

  MainOrder({
    this.id,
    required this.tableId,
    required this.employeeOrderId,
    required this.employeePaymentId,
    required this.clientId,
    required this.items,
    required this.status,
    required this.totalPrice,
    required this.discountPrice,
    required this.finalPrice,
    required this.paymentMethod,
    this.createdAt,
    this.paymentTime,
  });

  factory MainOrder.fromMap(String id, Map<String, dynamic> map) {
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      return null;
    }

    return MainOrder(
      id: id,
      tableId: map['tableId'] ?? '',
      employeeOrderId: map['employeeOrderId'],
      employeePaymentId: map['employeePaymentId'],
      clientId: map['clientId'],
      status: map['status'] ?? 'pending',
      createdAt: parseDate(map['createdAt']),
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      totalPrice: (map['totalPrice'] as num?)?.toDouble() ?? 0.0,
      discountPrice: (map['discountPrice'] as num?)?.toDouble() ?? 0.0,
      finalPrice: (map['finalPrice'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: map['paymentMethod'] ?? '',
      paymentTime: parseDate(map['paymentTime']),
    );
  }

  factory MainOrder.fromFirestore(Map<String, dynamic> data, String id) {
    return MainOrder(
      id: id,
      tableId: data['tableId'],
      employeeOrderId: data['employeeOrderId'],
      employeePaymentId: data['employeePaymentId'],
      clientId: data['clientId'],
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      totalPrice: (data['totalPrice'] ?? 0).toDouble(),
      discountPrice: (data['discountPrice'] ?? 0).toDouble(),
      finalPrice: (data['discountPrice'] ?? 0).toDouble(),
      paymentMethod: data['paymentMethod'],
      paymentTime: (data['paymentTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      items: (data['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "tableId": tableId,
      "employeeOrderId": employeeOrderId,
      "employeePaymentId": employeePaymentId,
      "clientId": clientId,
      "status": status,
      "items": items.map((e) => e.toMap()).toList(),
      "totalPrice": totalPrice,
      "discountPrice": discountPrice,
      "finalPrice": finalPrice,
      "paymentMethod": paymentMethod,
      "paymentTime": paymentTime,
      "createdAt": createdAt,
      // "tableId": tableId,
      // "status": status,
      // "createdAt": createdAt,
      // "items": items.map((e) => e.toMap()).toList(),
    };
  }
}

class OrderItem {
  final String id;
  final String foodId;
  final String foodName;
  final int quantity;
  final int servicedQuantity;
  final double price;
  final String? note;

  OrderItem({
    required this.id,
    required this.foodId,
    required this.foodName,
    required this.quantity,
    required this.servicedQuantity,
    required this.price,
    this.note,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] ?? '',
      foodId: map['foodId'] ?? '',
      foodName: map['foodName'] ?? '',
      quantity: map['quantity'] ?? 0,
      servicedQuantity: map['servicedQuantity'] ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      note: map['note'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "foodId": foodId,
      "foodName": foodName,
      "quantity": quantity,
      "servicedQuantity": servicedQuantity,
      "price": price,
      "note": note,
    };
  }

  bool get isFullyServed => servicedQuantity >= quantity;
}
