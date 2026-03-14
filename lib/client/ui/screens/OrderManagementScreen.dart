import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/controllers/TableController.dart';
import 'package:flutter_bookingtable/client/controllers/UserController.dart';
import 'package:flutter_bookingtable/client/data/models/Client.dart';
import 'package:flutter_bookingtable/client/data/models/ClientDiscount.dart';
import 'package:flutter_bookingtable/client/data/models/MainOrder.dart';
import 'package:flutter_bookingtable/client/data/models/Payment.dart';
import 'package:flutter_bookingtable/client/data/models/PaymentMethod.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bookingtable/client/data/models/Table.dart';
import 'package:flutter_bookingtable/client/controllers/OrderManagementController.dart';
import 'package:flutter_bookingtable/client/routes/app_routes.dart';

class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  late final RestaurantTable table;
  final ctrl = Get.put(OrderManagementController());
  final ctrlTable = Get.put(TableController());
  final ctrlUser = Get.put(UserController());

  final _currencyFormatter =
  NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    table = Get.arguments as RestaurantTable;
    ctrl.listenOrders(table.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Quản lý đơn • Bàn ${table.tableNumber}"),
      ),
      body: Stack(
        children: [
          Obx(() {
            if (ctrl.orders.isEmpty) {
              return const Center(child: Text("Chưa có order nào"));
            }

            final order = ctrl.orders.first;
            final filteredItems = ctrl.filteredItems(order);

            final allServiced = order.items.isNotEmpty &&
                order.items.every((e) => e.isFullyServed);

            return Column(
              children: [
                // 🔹 Thanh filter
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Obx(() => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip("Tất cả", OrderFilter.all),
                        const SizedBox(width: 8),
                        _buildFilterChip("Chưa lên đủ món", OrderFilter.notFullyServed),
                        const SizedBox(width: 8),
                        _buildFilterChip("Đã lên đủ món", OrderFilter.fullyServed),
                      ],
                    ),
                  )),
                ),

                // 🔹 Danh sách món
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredItems.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return _buildOrderItem(order.id ?? "", item, index);
                    },
                  ),
                ),

                // 🔹 Bottom Bar
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
                    border: Border.all(color: Colors.black12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Số lượng món: ${ctrl.calcTotalQty(order.items)}",
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Thành tiền (tạm tính): ${_currencyFormatter.format(ctrl.calcTotalPrice(order.items))}",
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => Get.toNamed(AppRoutes.order, arguments: table),
                              icon: const Icon(Icons.add_circle_outline),
                              label: const Text("Gọi thêm"),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8), // khoảng cách
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: allServiced ? () => _showCustomerForm(order) : null,
                              icon: const Icon(Icons.payments),
                              label: const Text("Thanh toán"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          // Expanded(
                          //   child: ElevatedButton(
                          //     onPressed: allServiced ? () => _showPaymentDialog(order) : null,
                          //     style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          //     child: const Text("Thanh toán", style: TextStyle(color: Colors.white)),
                          //   ),
                          // ),
                          // const SizedBox(width: 8),
                          // Expanded(
                          //   child: ElevatedButton(
                          //     onPressed: allServiced ? () => _showPaymentQrDialog(order) : null,
                          //     style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          //     child: const Text("Thanh toán (Quét mã)", style: TextStyle(color: Colors.white)),
                          //   ),
                          // ),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            );
          }),
          // 🔹 Overlay loading
          Obx(() {
            if (ctrl.isLoading.value) {
              return Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      )
    );
  }

  Future<void> _showPaymentQrDialog({
    required MainOrder order, Client? client
  }) async {
    final totalPrice = ctrl.orders.first.totalPrice;

    // Nếu khách có tkhoan thì tính discount | khoông = 0
    final discountPrice = client != null ? client.calcDiscountPrice(totalPrice) : 0;
    final finalPrice = totalPrice - discountPrice;

    final BANK_ID = "970415";
    final BANK_ACCOUNT_NO = "109869595383";
    final BANK_AMOUNT = finalPrice.toString();
    final BANK_TEMPLATE = "077gWtx";
    final BANK_DESCRIPTION = order.id;
    final BANK_ACCOUNT_NAME = "DO TRUONG GIANG";

    final BANK_PATH = "$BANK_ID-$BANK_ACCOUNT_NO-$BANK_TEMPLATE.jpg?amount=$BANK_AMOUNT&addInfo=$BANK_DESCRIPTION&accountName=$BANK_ACCOUNT_NAME";

    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text("Xác nhận thanh toán (Trả thẻ)"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.network(
                  "https://img.vietqr.io/image/$BANK_PATH",
                  height: 400, // nhỏ hơn để tránh tràn
                  width: 300,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const SizedBox(
                      height: 400,
                      width: 300,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 400,
                      width: 300,
                      child: Center(child: Icon(Icons.error, color: Colors.red)),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Số lượng món:"),
                  Text("\t${ctrl.calcTotalQty(order.items)}"),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Tổng tiền:"),
                  Text("\t${_currencyFormatter.format(totalPrice)}"),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Giảm giá ${client!= null ? ' (Thành viên ${clientPointToString(client.point)})' : ''}:",
                      softWrap: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      "\t${client != null ? "- ${_currencyFormatter.format(client.calcDiscountPrice(totalPrice))}" : _currencyFormatter.format(0)}",
                      textAlign: TextAlign.right,
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Phải trả:", style: TextStyle(color: Colors.green),),
                  Text("\t${_currencyFormatter.format(finalPrice)}", style: TextStyle(color: Colors.green)),
                ],
              ),
              const SizedBox(height: 5),
              const Text("Thanh toán xong?"),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text("Xác nhận"),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final changeAmount = 0;

      await ctrlUser.loadUser();

      final newOrder = {
        ...order.toMap(),
        "employeePaymentId": ctrlUser.user.value!.id,
        "clientId": client?.id,
        "status": "paid",
        "discountPrice": discountPrice,
        "finalPrice": finalPrice,
        "paymentMethod": paymentMethodToString(PaymentMethod.qr),
      };

      // Thêm payment mới và update Order
      await ctrl.checkoutOrder(
          MainOrder.fromMap(newOrder["id"], newOrder),
          Payment(
            totalAmount: finalPrice,
            amountPaid: finalPrice,
            changeAmount: 0.toDouble(),
            orderId: order.id ?? "",
            clientId: client?.id,
            employeeId: ctrlUser.user.value!.id,
            paymentMethod: paymentMethodToString(PaymentMethod.qr),
            transactionCode: DateTime.now().millisecondsSinceEpoch.toString(),
          ),
          client
      );

      Get.snackbar(
        "Thành công",
        "Thanh toán thành công cho bàn ${table.tableNumber}\nTiền thối lại: ${_currencyFormatter.format(changeAmount)}",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
      );
    }
  }

  Future<void> _showPaymentDialog({
    required MainOrder order, Client? client
}) async {
    // final totalPrice = ctrl.calcTotalPrice(order.items);
    final totalPrice = ctrl.orders.first.totalPrice;

    // Nếu khách có tkhoan thì tính discount | khoông = 0
    final discountPrice = client != null ? client.calcDiscountPrice(totalPrice) : 0;
    final finalPrice = totalPrice - discountPrice;
    final textController = TextEditingController(text: finalPrice.toStringAsFixed(0));

    double amountPaid = finalPrice;
    bool isValid = true;

    final confirm = await Get.dialog<bool>(
      StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Xác nhận thanh toán"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Số lượng món:"),
                    Text("\t${ctrl.calcTotalQty(order.items)}"),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Tổng tiền:"),
                    Text("\t${_currencyFormatter.format(totalPrice)}"),
                  ],
                ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Giảm giá ${client!= null ? ' (Thành viên ${clientPointToString(client.point)})' : ''}:",
                      softWrap: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      "\t${client != null ? "- ${_currencyFormatter.format(client.calcDiscountPrice(totalPrice))}" : _currencyFormatter.format(0)}",
                      textAlign: TextAlign.right,
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Phải trả:", style: TextStyle(color: Colors.green),),
                    Text("\t${_currencyFormatter.format(finalPrice)}", style: TextStyle(color: Colors.green)),
                  ],
                ),
                const SizedBox(height: 20),

                // 🔹 Input số tiền khách đưa
                TextField(
                  controller: textController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Số tiền khách đưa",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    final parsed = double.tryParse(val) ?? 0;
                    setState(() {
                      amountPaid = parsed;
                      isValid = amountPaid >= finalPrice;
                    });
                  },
                ),

                const SizedBox(height: 8),
                if (!isValid)
                  const Text(
                    "❌ Số tiền phải lớn hơn hoặc bằng tổng tiền!",
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text("Hủy"),
              ),
              ElevatedButton(
                onPressed: isValid
                    ? () => Get.back(result: true)
                    : null, // disable nếu chưa hợp lệ
                child: const Text("Xác nhận"),
              ),
            ],
          );
        },
      ),
    );

    if (confirm == true) {
      final changeAmount = amountPaid - finalPrice;

      await ctrlUser.loadUser();

      final newOrder = {
        ...order.toMap(),
        "employeePaymentId": ctrlUser.user.value!.id,
        "clientId": client?.id,
        "status": "paid",
        "discountPrice": discountPrice,
        "finalPrice": finalPrice,
        "paymentMethod": paymentMethodToString(PaymentMethod.tm),
      };

      // Thêm payment mới và update Order
      await ctrl.checkoutOrder(
        MainOrder.fromMap(newOrder["id"], newOrder),
        Payment(
          totalAmount: finalPrice,
          amountPaid: amountPaid,
          changeAmount: changeAmount,
          orderId: order.id ?? "",
          clientId: client?.id,
          employeeId: ctrlUser.user.value!.id,
          paymentMethod: paymentMethodToString(PaymentMethod.tm),
          transactionCode: DateTime.now().millisecondsSinceEpoch.toString(),
        ),
        client
      );

      Get.snackbar(
        "Thành công",
        "Thanh toán thành công cho bàn ${table.tableNumber}\nTiền thối lại: ${_currencyFormatter.format(changeAmount)}",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
      );
    }
  }

  Future<void> _showCustomerForm(MainOrder order) async {
    final phoneController = TextEditingController();
    final nameController = TextEditingController();
    bool isValidPhone = true;
    List<Client> searchResults = [];
    Client? selectedClient;

    final confirm = await Get.dialog<bool>(
      StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Thông tin khách hàng"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Nhập số điện thoại
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: "Số điện thoại",
                      border: const OutlineInputBorder(),
                      errorText: isValidPhone ? null : "Số điện thoại không hợp lệ",
                    ),
                    onChanged: (val) async {
                      setState(() {
                        isValidPhone = RegExp(r'^[0-9]{9,11}$').hasMatch(val);
                      });

                      if (val.length >= 2) {
                        final results = await ctrl.searchClientByPhone(val);
                        setState(() {
                          searchResults = results ?? [];
                          selectedClient = null;
                          nameController.text = "";
                        });
                      } else {
                        setState(() {
                          searchResults = [];
                        });
                      }
                    },
                  ),

                  // Hiển thị danh sách gợi ý
                  if (searchResults.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      constraints: const BoxConstraints(maxHeight: 150),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          children: searchResults.map((client) {
                            return ListTile(
                              title: Text(client.name),
                              subtitle: Text(client.phone),
                              onTap: () {
                                setState(() {
                                  selectedClient = client;
                                  isValidPhone = true;
                                  phoneController.text = client.phone;
                                  nameController.text = client.name;
                                  searchResults = [];
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                  const SizedBox(height: 10),

                  // Nhập tên KH (có thể disable nếu chọn KH có sẵn)
                  TextField(
                    controller: nameController,
                    enabled: selectedClient == null,
                    decoration: const InputDecoration(
                      labelText: "Tên khách hàng",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {

                          // Nếu chưa điền thông tin => Khách vãng lai
                          if(phoneController.text.isEmpty && nameController.text.isEmpty){
                            Get.back();
                            _showPaymentDialog(order: order);
                            return;
                          }

                          // Báo lỗi: có validate | đã nhập sdt nhưng chưa nhập tên
                          if (!isValidPhone ||
                              (selectedClient == null && nameController.text.isEmpty)) {
                            Get.snackbar("Lỗi", "Vui lòng nhập đầy đủ thông tin hợp lệ",
                                backgroundColor: Colors.red.shade100);
                            return;
                          }

                          // Nếu là KH mới
                          if (selectedClient == null) {
                            // Check sđt (đã validate) có tồn tại chưa
                            final ExistedClient = await ctrl.getClientByPhone(phoneController.text);

                            if(ExistedClient.isNotEmpty){
                              Get.snackbar("Lỗi", "Sđt của khách hàng này đã được đăng ký trước đó!!!",
                                  backgroundColor: Colors.red.shade100);
                              return;
                            }

                            final createdClient = await ctrl.createClient(phone: phoneController.text, name: nameController.text);

                            Get.back();
                            _showPaymentDialog(order: order, client: createdClient);
                          }

                          Get.back();
                          _showPaymentDialog(order: order, client: selectedClient);
                        },
                        icon: const Icon(Icons.attach_money),
                        label: const Text("Tiền mặt"),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {

                          // Nếu chưa điền thông tin => Khách vãng lai
                          if(phoneController.text.isEmpty && nameController.text.isEmpty){
                            Get.back();
                            _showPaymentQrDialog(order: order);
                            return;
                          }

                          // Báo lỗi: có validate | đã nhập sdt nhưng chưa nhập tên
                          if (!isValidPhone ||
                              (selectedClient == null && nameController.text.isEmpty)) {
                            Get.snackbar("Lỗi", "Vui lòng nhập đầy đủ thông tin hợp lệ",
                                backgroundColor: Colors.red.shade100);
                            return;
                          }

                          // Nếu là KH mới
                          if (selectedClient == null) {
                            // Check sđt (đã validate) có tồn tại chưa
                            final ExistedClient = await ctrl.getClientByPhone(phoneController.text);

                            if(ExistedClient.isNotEmpty){
                              Get.snackbar("Lỗi", "Sđt của khách hàng này đã được đăng ký trước đó!!!",
                                  backgroundColor: Colors.red.shade100);
                              return;
                            }

                            final createdClient = await ctrl.createClient(phone: phoneController.text, name: nameController.text);

                            Get.back();
                            _showPaymentQrDialog(order: order, client: createdClient);
                          }

                          Get.back();
                          _showPaymentQrDialog(order: order, client: selectedClient);
                        },
                        icon: const Icon(Icons.qr_code),
                        label: const Text("QR"),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      ),
                    ],
                  )
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text("Hủy"),
              ),
            ],
          );
        },
      ),
    );

    if (confirm == true) {
      // xử lý sau khi thanh toán (nếu cần)
    }
  }




  /// 🔹 Widget filter chip
  Widget _buildFilterChip(String label, OrderFilter filterValue) {
    return ChoiceChip(
      label: Text(label),
      selected: ctrl.filter.value == filterValue,
      onSelected: (_) => ctrl.filter.value = filterValue,
    );
  }

  /// 🔹 Widget hiển thị từng món ăn
  Widget _buildOrderItem(String orderId, OrderItem item, int index) {
    return ListTile(
      title: Text(
        "Món ${item.foodName}",
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Đã lên: ${item.servicedQuantity}/${item.quantity}"),
          Text("Đơn giá: ${_currencyFormatter.format(item.price)}"),
          if (item.note != null && item.note!.isNotEmpty)
            Text("Ghi chú: ${item.note}"),
        ],
      ),
      trailing: item.isFullyServed
          ? const Text("Đã lên đủ món",
          style: TextStyle(color: Colors.red))
          : Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showEditQtyDialog(orderId, item),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.orange),
            onPressed: () => _deleteItem(orderId, item.toMap()),
          ),
          IconButton(
            icon: const Icon(Icons.local_dining, color: Colors.green),
            onPressed: () => _showMarkServicedDialog(orderId, item),
          ),
        ],
      ),
    );
  }

  /// 🔹 Dialog chỉnh sửa số lượng
  Future<void> _showEditQtyDialog(String orderId, OrderItem item) async {
    int maxAvailableQuanlity = await ctrl.getAvailableQuanlityOfMenuItem(item.foodId);
    int newQty = item.quantity;

    final result = await Get.dialog<int>(
      StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Chỉnh sửa số lượng món"),
            content: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: newQty > 1
                      ? () => setState(() => newQty--)
                      : null,
                ),
                Text("$newQty",
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: newQty < maxAvailableQuanlity ? () => setState(() => newQty++) : null,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text("Hủy"),
              ),
              ElevatedButton(
                onPressed: () => Get.back(result: newQty),
                child: const Text("Xác nhận"),
              ),
            ],
          );
        },
      ),
    );

    if (result != null && result > 0) {
      await ctrl.editQty(orderId, item.id, result);
    }
  }

  Future<void> _deleteItem(String orderId, Map<String, dynamic> item) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text("Xóa món"),
        content: const Text("Bạn có chắc muốn xóa món này?"),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text("Hủy")),
          ElevatedButton(
              onPressed: () => Get.back(result: true),
              child: const Text("Xóa")),
        ],
      ),
    );
    if (confirm == true) {
      ctrl.deleteItem(orderId, item["id"]);
      // await FirebaseFirestore.instance.collection("orders").doc(orderId).update({ "items": FieldValue.arrayRemove([item]) });
    }
  }

  /// 🔹 Dialog đánh dấu đã phục vụ
  Future<void> _showMarkServicedDialog(String orderId, OrderItem item) async {
    int newServiced = item.servicedQuantity;
    bool fullChecked = item.isFullyServed;

    final result = await Get.dialog<int>(
      StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Cập nhật số lượng đã lên"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: newServiced > item.servicedQuantity
                          ? () => setState(() {
                        newServiced--;
                        fullChecked = newServiced == item.quantity;
                      })
                          : null,
                    ),
                    Text("$newServiced",
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: newServiced < item.quantity
                          ? () => setState(() {
                        newServiced++;
                        fullChecked = newServiced == item.quantity;
                      })
                          : null,
                    ),
                  ],
                ),
                Row(
                  children: [
                    Checkbox(
                      value: fullChecked,
                      onChanged: (val) {
                        setState(() {
                          fullChecked = val ?? false;
                          if (fullChecked) newServiced = item.quantity;
                        });
                      },
                    ),
                    const Expanded(child: Text("Đã lên đủ món")),
                  ],
                )
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text("Hủy"),
              ),
              ElevatedButton(
                onPressed: () => Get.back(result: newServiced),
                child: const Text("Xác nhận"),
              ),
            ],
          );
        },
      ),
    );

    if (result != null) {
      await ctrl.updateServicedQuantity(orderId, item.id, result);
    }
  }
}
