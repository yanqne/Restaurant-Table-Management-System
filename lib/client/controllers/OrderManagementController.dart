import 'package:flutter_bookingtable/client/data/models/Client.dart';
import 'package:flutter_bookingtable/client/data/models/MainOrder.dart';
import 'package:flutter_bookingtable/client/data/models/Payment.dart';
import 'package:flutter_bookingtable/client/data/repositories/ClientRespository.dart';
import 'package:flutter_bookingtable/client/data/repositories/MenuRespository.dart';
import 'package:flutter_bookingtable/client/data/repositories/OrderResponsitory.dart';
import 'package:get/get.dart';
import 'package:flutter_bookingtable/client/controllers/TableController.dart';

enum OrderFilter { all, notFullyServed, fullyServed }

class OrderManagementController extends GetxController {
  final OrderRepository _repo = OrderRepository();
  final _repoClient = ClientRepository();
  final _repoMenu = MenuRepository();

  final Rx<OrderFilter> filter = OrderFilter.all.obs;
  final RxList<MainOrder> orders = <MainOrder>[].obs;

  final isLoading = false.obs;

  void listenOrders(String tableId) {
    _repo.streamOrdersByTable(tableId).listen((list) {
      orders.assignAll(list);
    });
  }

  List<OrderItem> filteredItems(MainOrder order) {
    final items = order.items;

    final filtered = items.where((item) {
      switch (filter.value) {
        case OrderFilter.all:
          return true;
        case OrderFilter.notFullyServed:
          return !item.isFullyServed;
        case OrderFilter.fullyServed:
          return item.isFullyServed;
      }
    }).toList();

    filtered.sort((a, b) {
      if (!a.isFullyServed && b.isFullyServed) return -1;
      if (a.isFullyServed && !b.isFullyServed) return 1;
      return 0;
    });

    return filtered;
  }

  int calcTotalQty(List<OrderItem> items) {
    return items.fold(0, (sum, e) => sum + e.quantity);
  }

  double calcTotalPrice(List<OrderItem> items) {
    return items.fold(0, (sum, e) => sum + e.price * e.quantity);
  }

  Future<void> checkoutOrder(MainOrder order,Payment payment, Client? client) async {
    isLoading.value = true;
    await _repo.checkoutOrder(payment);
    await updateOrder(order);
    if(client != null){
      final newPoint = client.point + (payment.totalAmount / 1000).floor();

      await _repoClient.addPoint(client.id, newPoint);
    }
    // Cập nhật lại trạng thái có đơn của bàn để UI có thể đổi trạng thái ngay
    try {
      final tableCtrl = Get.find<TableController>();
      final hasPending = await tableCtrl.checkTableIsHaveOrderPending(order.tableId);
      tableCtrl.isHaveOrderPending.value = hasPending;
    } catch (_) {}

    isLoading.value = false;
  }

  Future<void> updateOrder(MainOrder order) async{
    await _repo.updateOrderToPaid(order);
  }

  Future<List<Client>> getClientByPhone(String phone) async {
    // call Firestore hoặc API lấy khách hàng theo phone
    final result = await _repoClient.getClientByPhone(phone);
    return result;
  }

  Future<int> getAvailableQuanlityOfMenuItem(String menuItemId) async{
    final food = await _repoMenu.getById(menuItemId);
    if(food!=null){
      return food.availableQuantity ?? 9999999;
    }

    return 9999999;
  }


  Future<List<Client>> searchClientByPhone(String phone) async {
    // call Firestore hoặc API lấy khách hàng theo phone
    final result = await _repoClient.searchClientByPhone(phone);
    return result;
  }

  Future<Client> createClient({
    required String name,
    required String phone,
  }) async {
    // lưu KH mới
    return await _repoClient.createClient(name: name, phone: phone);
  }

  Future<void> editQty(String orderId, String itemId, int newQuantity,) async {
    isLoading.value = true;
    await _repo.updateItemQuantity(orderId, itemId, newQuantity);
    isLoading.value = false;
  }

  Future<void> deleteItem(String orderId, String itemId) async {
    isLoading.value = true;
    await _repo.deleteItem(orderId, itemId);
    isLoading.value = false;
  }

  Future<void> updateServicedQuantity(String orderId, String itemId, int newQuantity,) async {
    isLoading.value = true;
    await _repo.updateServicedQuantity(orderId, itemId, newQuantity,);
    isLoading.value = false;
  }
}
