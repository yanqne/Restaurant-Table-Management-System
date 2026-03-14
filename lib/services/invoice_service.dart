import '../models/invoice.dart';
import '../models/invoice_detail.dart';

class InvoiceService {
  // Fake list hóa đơn
  final List<Invoice> _invoices = [
    Invoice(
      id: "HD001",
      tableName: "Bàn 1",
      employeeName: "Nguyễn Văn A",
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      totalAmount: 250000,
    ),
    Invoice(
      id: "HD002",
      tableName: "Bàn 2",
      employeeName: "Trần Thị B",
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      totalAmount: 180000,
    ),
  ];

  // Fake chi tiết hóa đơn
  final Map<String, List<InvoiceDetail>> _invoiceDetails = {
    "HD001": [
      InvoiceDetail(invoiceId: "HD001", itemName: "Cà phê sữa", quantity: 2, price: 30000),
      InvoiceDetail(invoiceId: "HD001", itemName: "Bánh ngọt", quantity: 1, price: 50000),
      InvoiceDetail(invoiceId: "HD001", itemName: "Trà đào", quantity: 1, price: 40000),
    ],
    "HD002": [
      InvoiceDetail(invoiceId: "HD002", itemName: "Trà sữa", quantity: 2, price: 45000),
      InvoiceDetail(invoiceId: "HD002", itemName: "Bánh mì", quantity: 2, price: 45000),
    ],
  };

  List<Invoice> getInvoices() => _invoices;

  List<InvoiceDetail> getInvoiceDetails(String invoiceId) {
    return _invoiceDetails[invoiceId] ?? [];
  }
}
