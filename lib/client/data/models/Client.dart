import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bookingtable/client/data/models/ClientDiscount.dart';

class Client {
  final String id;
  final String name;
  final String phone;
  final double point;
  final DateTime createdAt;

  Client({
    required this.id,
    required this.name,
    required this.phone,
    required this.point,
    required this.createdAt,
  });

  factory Client.fromJson(Map<String, dynamic> json, String id) {
    return Client(
      id: id,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      point: json['point'] ?? 0,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "phone": phone,
      "point": point,
      "createdAt": createdAt,
    };
  }

  double calcDiscountPrice(double totalPrice){
    final discount = clientDiscountLevelToPrice(clientPointToLevel(point));

    final discountPriceFromPercent = (totalPrice * discount.percent) / 100; // Tổng * %
    final finalDiscount = discountPriceFromPercent >= discount.price ? discount.price : discountPriceFromPercent;

    return finalDiscount;
  }
}