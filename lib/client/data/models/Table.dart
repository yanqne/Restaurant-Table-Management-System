

import 'package:flutter_bookingtable/client/data/models/TableStatus.dart';

class Floor{
  final String id;
  final int number;

  Floor({
        required this.id,
        required this.number,
  });

  factory Floor.fromFirestore(Map<String, dynamic> data, String id) {
    return Floor(
      id: id,
      number: data["number"],
    );
  }
}

class RestaurantTable {
  final String id;
  final int tableNumber;   // Bàn 1, Bàn 2...
  final int floor;     // Tầng
  final TableStatus status;
  final List<Map<String, dynamic>> mergedWith; // id các bàn đã ghép chung (nếu có)
  final int seats;
  // final int? availableQuantity;

  RestaurantTable({
    required this.id,
    required this.tableNumber,
    required this.floor,
    required this.status,
    required this.seats,
    // required this.availableQuantity,
    this.mergedWith = const [],
  });

  factory RestaurantTable.fromMap(Map<String, dynamic> map, String id) {
    return RestaurantTable(
      id: id,
      tableNumber: (map['tableNumber'] ?? 1) as int,
      floor: (map['floor'] ?? 1) as int,
      status: statusFromString(map['status'] ?? 'available'),
      seats: (map['seats'] ?? 4) as int,
      // availableQuantity: (map['availableQuantity']) as int,
      mergedWith: List<Map<String, dynamic>>.from(map['mergedWith'] ?? const []),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': tableNumber,
    'floor': floor,
    'status': statusToKeyString(status),
    'seats': seats,
    'mergedWith': mergedWith,
  };

  RestaurantTable copyWith({
    int? tableNumber,
    int? floor,
    TableStatus? status,
    int? seats,
    // int? availableQuantity,
    List<Map<String, dynamic>>? mergedWith,
  }) {
    return RestaurantTable(
      id: id,
      tableNumber: tableNumber ?? this.tableNumber,
      floor: floor ?? this.floor,
      status: status ?? this.status,
      seats: seats ?? this.seats,
      // availableQuantity: availableQuantity ?? this.availableQuantity,
      mergedWith: mergedWith ?? this.mergedWith,
    );
  }
}
