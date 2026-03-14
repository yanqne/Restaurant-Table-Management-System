import 'package:cloud_firestore/cloud_firestore.dart';

class ReportService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Lấy toàn bộ orders từ Firestore
  Future<List<Map<String, dynamic>>> getOrders() async {
    try {
      QuerySnapshot snapshot = await _db.collection("orders").get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          "id": data["id"] ?? doc.id,
          "total": (data["total"] as num?)?.toInt() ?? 0,
          "date": (data["date"] is Timestamp)
              ? (data["date"] as Timestamp).toDate().toIso8601String()
              : (data["date"] ?? ""),
          "taxAmount": (data["taxAmount"] as num?)?.toInt() ?? 0,
          "serviceCharge": (data["serviceCharge"] as num?)?.toInt() ?? 0,
          "paymentMethod": data["paymentMethod"] ?? "Unknown",
          "items": List<Map<String, dynamic>>.from(data["items"] ?? []),
        };
      }).toList();
    } catch (e) {
      print("Lỗi khi lấy orders: $e");
      return [];
    }
  }

  /// Tổng doanh thu
  Future<int> getTotalRevenue() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('payments')
        .get();

    int total = 0;
    for (var doc in snapshot.docs) {
      total += (doc['totalAmount'] as num).toInt();
    }
    return total;
  }

  /// Tổng VAT
  Future<int> getTotalVAT() async {
    final orders = await getOrders();
    return orders.fold<int>(0, (sum, o) => sum + (o["taxAmount"] as int));
  }

  /// Tổng phí dịch vụ
  Future<int> getTotalServiceCharge() async {
    final orders = await getOrders();
    return orders.fold<int>(0, (sum, o) => sum + (o["serviceCharge"] as int));
  }

  /// Số lượng đơn hàng
Future<int> getOrderCount() async {
  final snapshot = await FirebaseFirestore.instance
      .collection('orders')
      .where('status', isEqualTo: 'paid')
      .get();
  return snapshot.docs.length;
} 

  /// AOV = Average Order Value
Future<double> getAOV() async {
  final revenue = await getTotalRevenue();
  final count = await getOrderCount();
  if (count == 0) return 0;
  return revenue / count;
}
  /// Doanh thu theo ngày trong tuần
  Future<Map<String, int>> getRevenueByDay() async {
  final snapshot = await FirebaseFirestore.instance
      .collection('payments')
      .orderBy('createdAt')
      .get();

  Map<String, int> data = {};
  for (var doc in snapshot.docs) {
    final ts = doc['createdAt'] as Timestamp;
    final date = DateTime.fromMillisecondsSinceEpoch(ts.millisecondsSinceEpoch);
    final day = "${date.day}/${date.month}";
    data[day] = (data[day] ?? 0) + (doc['totalAmount'] as num).toInt();
  }
  return data;
}


  /// Doanh thu theo tuần trong tháng
 Future<Map<String, int>> getRevenueByWeek({required int year, required int month}) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('payments') // hoặc 'orders' nếu bạn muốn
      .get();

  final revenue = {
    "Tuần 1": 0,
    "Tuần 2": 0,
    "Tuần 3": 0,
    "Tuần 4": 0,
  };

  for (var doc in snapshot.docs) {
    // Lấy timestamp (có thể là createdAt hoặc paymentTime)
    final ts = doc['createdAt'] as Timestamp;
    final date = ts.toDate();

    if (date.year == year && date.month == month) {
      final week = ((date.day - 1) ~/ 7) + 1;
      revenue["Tuần $week"] = (revenue["Tuần $week"] ?? 0) + (doc['totalAmount'] as num).toInt();
    }
  }

  return revenue;
}

  /// Doanh thu theo tháng trong năm
 Future<Map<String, int>> getRevenueByMonth({required int year}) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('payments') // hoặc 'orders'
      .get();

  // Khởi tạo 12 tháng đều = 0
  final revenue = {for (var i = 1; i <= 12; i++) "$i": 0};

  for (var doc in snapshot.docs) {
    // Nếu dùng collection payments
    final ts = doc['createdAt'] as Timestamp;
    final date = ts.toDate();

    if (date.year == year) {
      final month = date.month.toString();
      revenue[month] =
          (revenue[month] ?? 0) + (doc['totalAmount'] as num).toInt();
    }
  }

  return revenue;
}

  /// Doanh thu theo năm
 Future<Map<String, int>> getRevenueByYear() async {
  final snapshot = await FirebaseFirestore.instance
      .collection('payments')
      .get();

  final revenue = <String, int>{};

  for (var doc in snapshot.docs) {
    final ts = doc['createdAt'] as Timestamp;   // Timestamp Firestore
    final date = ts.toDate();
    final year = date.year.toString();

    revenue[year] = (revenue[year] ?? 0) + (doc['totalAmount'] as num).toInt();
  }

  return revenue;
}

  /// Doanh thu theo giờ
 Future<Map<int, int>> getOrderCountByHour() async {
  final snapshot = await FirebaseFirestore.instance
      .collection('orders')
      .where('status', isEqualTo: 'paid')
      .get();

  Map<int, int> data = {};
  for (var doc in snapshot.docs) {
    final ts = doc['paymentTime'] as Timestamp;
    final date = ts.toDate();
    data[date.hour] = (data[date.hour] ?? 0) + 1;
  }
  return data;
}


  /// MoM = Month over Month
  Future<double> getMoM({required int year, required int month}) async {
    final revenueThis = (await getRevenueByMonth(year: year))["$month"] ?? 0;
    final revenuePrev = (await getRevenueByMonth(year: year))["${month - 1}"] ?? 0;
    if (revenuePrev == 0) return 0;
    return ((revenueThis - revenuePrev) / revenuePrev) * 100;
  }

  /// YoY = Year over Year
  Future<double> getYoY({required int year, required int month}) async {
    final revenueThis = (await getRevenueByMonth(year: year))["$month"] ?? 0;
    final revenueLast = (await getRevenueByMonth(year: year - 1))["$month"] ?? 0;
    if (revenueLast == 0) return 0;
    return ((revenueThis - revenueLast) / revenueLast) * 100;
  }

  /// Món bán chạy
 Future<List<Map<String, dynamic>>> getTopItems({int top = 10}) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('orders')
      .where('status', isEqualTo: 'paid')
      .get();

  Map<String, int> itemCount = {};
  for (var doc in snapshot.docs) {
    final items = List<Map<String, dynamic>>.from(doc['items']);
    for (var item in items) {
      final name = item['foodName'];
      final qty = (item['quantity'] as num).toInt();
      itemCount[name] = (itemCount[name] ?? 0) + qty;
    }
  }

  final sorted = itemCount.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return sorted.take(top).map((e) => {
    'name': e.key,
    'quantity': e.value,
  }).toList();
}

  Future<List<Map<String, dynamic>>> getBestSellingItems({int top = 10}) async {
    final orders = await getOrders();
    final Map<String, int> itemCount = {};

    for (var order in orders) {
      final List items = order["items"] ?? [];
      for (var item in items) {
        final name = item["name"] ?? "Unknown";
        final quantity = (item["quantity"] as num?)?.toInt() ?? 0;
        itemCount[name] = (itemCount[name] ?? 0) + quantity;
      }
    }

    final sorted = itemCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(top).map((e) => {"name": e.key, "quantity": e.value}).toList();
  }
/// Doanh thu theo danh mục (dựa trên foodtypes)
 
  /// Tỉ lệ phương thức thanh toán
    Future<Map<String, int>> getPaymentMethodRatio() async {
      final snapshot = await FirebaseFirestore.instance
          .collection('payments')
          .get();

      Map<String, int> data = {};
      for (var doc in snapshot.docs) {
        final method = doc['paymentMethod'];
        data[method] = (data[method] ?? 0) + 1;
      }
      return data;
    }

  /// Lấy danh sách hóa đơn theo ngày (yyyy-MM-dd)
  Future<List<Map<String, dynamic>>> getInvoicesByDate(String dateStr) async {
    final orders = await getOrders();
    return orders.where((o) {
      final date = DateTime.parse(o["date"]);
      return "${date.year}-${date.month}-${date.day}" == dateStr;
    }).toList();
  }
}