class InvoiceDetail {
  final String invoiceId;
  final String itemName;
  final int quantity;
  final double price;

  InvoiceDetail({
    required this.invoiceId,
    required this.itemName,
    required this.quantity,
    required this.price,
  });

  double get total => quantity * price;
}
