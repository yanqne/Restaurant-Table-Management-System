import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';
import 'admin_invoice_detail_page.dart';

class AdminInvoicePage extends StatelessWidget {
  final OrderService orderService = OrderService();

  AdminInvoicePage({super.key});

  String _statusVi(String status) {
    switch (status) {
      case 'pending':
        return 'Chờ thanh toán';
      case 'paid':
        return 'Đã thanh toán';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FutureBuilder<List<OrderModel>>(
        future: orderService.getOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Không có hóa đơn nào"));
          }

          final orders = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                child: ListTile(
                  title: Text("Mã: ${order.id} - Bàn: ${order.tableId}"),
                  subtitle: Text(
                    "Thời gian: ${order.createdAt}\n"
                    "Tổng: ${order.finalPrice.toStringAsFixed(0)}đ\n"
                    "Trạng thái: ${_statusVi(order.status)}",
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminInvoiceDetailPage(order: order),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
