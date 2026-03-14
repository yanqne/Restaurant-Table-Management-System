import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../../models/order_model.dart';
import '../../models/order_item.dart';
import '../../services/order_service.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:flutter/services.dart';

class AdminInvoiceDetailPage extends StatelessWidget {
  final OrderModel order;
  final OrderService orderService = OrderService();

  AdminInvoiceDetailPage({super.key, required this.order});

  /// Tạo PDF POS-ready
Future<List<int>> _generatePosInvoicePdf(List<OrderItem> items) async {
  final pdf = pw.Document();
  final ttf = pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-VariableFont_wdth,wght.ttf"));

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.roll80,
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text(
              "NHÀ HÀNG ABC",
              style: pw.TextStyle(font: ttf, fontSize: 18, fontWeight: pw.FontWeight.bold),
              textAlign: pw.TextAlign.center,
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              "Hóa đơn #${order.id}",
              style: pw.TextStyle(font: ttf, fontSize: 14),
              textAlign: pw.TextAlign.center,
            ),
            pw.SizedBox(height: 8),
            pw.Text("Bàn: ${order.tableId}", style: pw.TextStyle(font: ttf, fontSize: 12)),
            pw.Text("Thời gian: ${order.createdAt}", style: pw.TextStyle(font: ttf, fontSize: 12)),
            pw.Divider(),
            for (var item in items)
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(item.foodName,
                      style: pw.TextStyle(font: ttf, fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text("SL: ${item.quantity} x ${item.price.toStringAsFixed(0)}đ",
                      style: pw.TextStyle(font: ttf, fontSize: 14)), // số lượng to hơn
                  pw.Divider(),
                ],
              ),
            pw.Text("Tổng: ${order.finalPrice.toStringAsFixed(0)}đ",
                style: pw.TextStyle(font: ttf, fontSize: 14, fontWeight: pw.FontWeight.bold)),
          ],
        );
      },
    ),
  );

  return pdf.save();
}


  /// Gửi email hóa đơn qua Python Flask
  Future<void> _sendInvoiceEmail(List<OrderItem> items, BuildContext context) async {
    try {
      final pdfBytes = await _generatePosInvoicePdf(items);
      final pdfBase64 = base64Encode(pdfBytes);

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("Chưa đăng nhập");
      final idToken = await user.getIdToken();

      final url = Uri.parse("http://10.0.3.2:5000/send_invoice"); // IP emulator / server
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "idToken": idToken,
          "invoiceId": order.id,
          "pdfBase64": pdfBase64,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      final data = jsonDecode(response.body);
      if (!(data["success"] ?? false)) {
        throw Exception("Gửi mail thất bại: ${data["error"]}");
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Hóa đơn đã gửi về email")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gửi hóa đơn thất bại: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Hóa đơn ${order.id}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.email),
            tooltip: "Gửi hóa đơn qua email",
            onPressed: () async {
              final items = await orderService.getOrderItems(order.id);
              await _sendInvoiceEmail(items, context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: FutureBuilder<List<OrderItem>>(
          future: orderService.getOrderItems(order.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("Không có chi tiết món"));
            }

            final items = snapshot.data!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Bàn: ${order.tableId}", style: const TextStyle(fontSize: 16)),
                Text("Thời gian: ${order.createdAt}"),
                Text("Phương thức: ${order.paymentMethod}"),
                Text("Trạng thái: ${order.status}"),
                const SizedBox(height: 16),
                const Text("Danh sách món:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Divider(),
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ListTile(
                        title: Text(item.foodName),
                        subtitle: Text(
                          "SL: ${item.quantity} x ${item.price.toStringAsFixed(0)}đ"
                          "${item.note.isNotEmpty ? "\nGhi chú: ${item.note}" : ""}",
                        ),
                        trailing: Text("${item.total.toStringAsFixed(0)}đ"),
                      );
                    },
                  ),
                ),
                const Divider(),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    "Tổng cộng: ${order.finalPrice.toStringAsFixed(0)}đ",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
