import 'package:cloud_firestore/cloud_firestore.dart';

class Payment {
  final String? id;
  final double totalAmount;
  final double amountPaid;
  final double changeAmount;
  final String orderId;
  final String paymentMethod;
  final String transactionCode;
  final String? clientId;
  final String employeeId;
  final DateTime? createdAt;

  Payment({
    // required this.id,
    this.id,
    required this.totalAmount,
    required this.amountPaid,
    required this.changeAmount,
    required this.orderId,
    required this.clientId,
    required this.employeeId,
    required this.paymentMethod,
    required this.transactionCode,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      "totalAmount": totalAmount,
      "amountPaid": amountPaid,
      "changeAmount": changeAmount,
      "orderId": orderId,
      "clientId": clientId,
      "employeeId": employeeId,
      "paymentMethod": paymentMethod,
      "transactionCode": transactionCode,
      "createdAt": FieldValue.serverTimestamp(),
    };
  }
}