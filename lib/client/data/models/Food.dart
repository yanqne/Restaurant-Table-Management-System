class Food {
  final String id;
  final String name;
  final double price;
  final String image;
  final String status;
  final String foodtypeId;
  final int? availableQuantity;

  Food({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.status,
    required this.foodtypeId,
    this.availableQuantity,
  });

  factory Food.fromFirestore(Map<String, dynamic> data, String id) {
    return Food(
      id: id,
      name: data['name'] ?? "Không tên",
      price: (data['price'] ?? 0).toDouble(),
      image: data['image'] ?? "https://placehold.co/100.png?text=Image",
      status: data['status'] ?? "available",
      foodtypeId: data['foodtype_id'] ?? "",
      availableQuantity: data['availableQuantity'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "price": price,
      "image": image,
      "status": status,
      "foodtype_id": foodtypeId,
      "availableQuantity": availableQuantity,
    };
  }
}
