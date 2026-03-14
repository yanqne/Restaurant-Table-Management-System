import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminClientPage extends StatelessWidget {
  const AdminClientPage({super.key});

  Future<List<Map<String, dynamic>>> _getClients() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('clients').get();

    List<Map<String, dynamic>> clients = [];

    for (var doc in snapshot.docs) {
      final clientData = doc.data();
      final clientId = doc.id;

      // lấy payments theo clientId
      final paymentsSnapshot = await FirebaseFirestore.instance
          .collection('payments')
          .where('clientId', isEqualTo: clientId)
          .get();

      // từ payments lấy orderId để join sang orders
      List<Map<String, dynamic>> orders = [];
      for (var payment in paymentsSnapshot.docs) {
        final orderId = payment['orderId'];
        final orderDoc = await FirebaseFirestore.instance
            .collection('orders')
            .doc(orderId)
            .get();

        if (orderDoc.exists) {
          orders.add({
            'orderId': orderId,
            'totalAmount': payment['totalAmount'],
            'amountPaid': payment['amountPaid'],
            'paymentMethod': payment['paymentMethod'],
            'createdAt': payment['createdAt'],
            'status': orderDoc['status'],
            'tableId': orderDoc['tableId'],
            'finalPrice': orderDoc['finalPrice'],
          });
        }
      }

      clients.add({
        'id': clientId,
        'name': clientData['name'] ?? '',
        'phone': clientData['phone'] ?? '',
        'point': clientData['point'] ?? 0,
        'orders': orders,
      });
    }

    return clients;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _getClients(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Không có khách hàng nào"));
          }

          final clients = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemCount: clients.length,
            itemBuilder: (context, index) {
              final client = clients[index];
              return Card(
                child: ExpansionTile(
                  title: Text("${client['name']} (${client['phone']})"),
                  subtitle: Text("Điểm: ${client['point']}"),
                  children: [
                    if (client['orders'].isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text("Chưa có hóa đơn nào"),
                      )
                    else
                      ...client['orders'].map<Widget>((order) {
                        return ListTile(
                          title: Text(
                              "Mã đơn: ${order['orderId']} - Bàn: ${order['tableId']}"),
                          subtitle: Text(
                            "Tổng: ${order['finalPrice']}đ\n"
                            "Thanh toán: ${order['amountPaid']} (${order['paymentMethod']})\n"
                            "Trạng thái: ${order['status']}",
                          ),
                        );
                      }).toList(),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
