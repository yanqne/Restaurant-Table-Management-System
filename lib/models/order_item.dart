class OrderItem {
  final String foodId;
  final String foodName;
  final int quantity;
  final double price;
  final String note;

  OrderItem({
    required this.foodId,
    required this.foodName,
    required this.quantity,
    required this.price,
    required this.note,
  });

  double get total => quantity * price;

  factory OrderItem.fromMap(Map<String, dynamic> data) {
    return OrderItem(
      foodId: data['foodId'] ?? '',
      foodName: data['foodName'] ?? '',
      quantity: data['quantity'] ?? 0,
      price: (data['price'] ?? 0).toDouble(),
      note: data['note'] ?? '',
    );
  }
}
