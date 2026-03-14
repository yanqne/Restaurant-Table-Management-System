class Invoice {
  final String id;
  final String tableName;
  final String employeeName;
  final DateTime createdAt;
  final double totalAmount;

  Invoice({
    required this.id,
    required this.tableName,
    required this.employeeName,
    required this.createdAt,
    required this.totalAmount,
  });
}
