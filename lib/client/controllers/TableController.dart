import 'package:flutter_bookingtable/client/data/models/Table.dart';
import 'package:flutter_bookingtable/client/data/models/TableStatus.dart';
import 'package:flutter_bookingtable/client/data/repositories/OrderResponsitory.dart';
import 'package:flutter_bookingtable/client/data/repositories/TableResponsitory.dart';
import 'package:get/get.dart';

class TableController extends GetxController {
  final _repo = TableRepository();
  final _repoFloor = FloorRepository();
  final _repoOrder = OrderRepository();
  final isLoading = true.obs;
  final currentFloor = 1.obs;
  final tables = <RestaurantTable>[].obs;

  final currentTable = Rxn<RestaurantTable>();
  final isMergeTable = false.obs;
  final isHaveOrderPending = false.obs;

  // trạng thái filter hiện tại (null = tất cả)
  final filterStatus = Rxn<TableStatus>();

  // danh sách sau khi lọc
  RxList<RestaurantTable> filteredTables = <RestaurantTable>[].obs;

  @override
  void onInit() {
    super.onInit();
    _listenFloor();
    _listenFilter();
  }

  Future<RestaurantTable?> getTableById(String tableId) async => await _repo.getTableById(tableId);

  Stream<List<Floor>> getFloor() => _repoFloor.streamFloors();

  Future<void> setCurrentTable(RestaurantTable table) async {
    currentTable.value = table;

    // Kiểm tra nếu table != null và có mergedWith
    isMergeTable.value = table.mergedWith.isNotEmpty;

    // Kiểm tra table đang có Order đang pending không
    isHaveOrderPending.value = await checkTableIsHaveOrderPending(table.id);
  }

  Future<bool> checkTableIsHaveOrderPending (String tableId) async {
    final result = await _repoOrder.checkTableIsHaveOrderPending(tableId);

    return result;
  }

  /// Cập nhật danh sách merge của bàn hiện tại
  void setMergedListOfCurrentTable(List<Map<String,dynamic>> mergedList) {
    print("Danh sách merge trước khi cập nhật: " + (currentTable.value?.mergedWith.toString() ?? ""));
    if (currentTable.value != null) {
      currentTable.update((val) {
        if (val != null) {
          val.mergedWith.clear();
          val.mergedWith.addAll(mergedList);
        }
      });
      final oldTable = currentTable.value;
      if (oldTable != null) {
        // Tạo object mới với status mới
        currentTable.value = oldTable.copyWith(status: statusFromString(statusToKeyString(TableStatus.occupied)));
      }
      if (currentTable.value!.mergedWith.isEmpty) {
        isMergeTable.value = false;
      } else {
        isMergeTable.value = true;
      }
    }
    print("Danh sách merge sau khi cập nhật: " + (currentTable.value?.mergedWith.toString() ?? ""));
  }

  void _listenFloor() {
    ever<int>(currentFloor, (floor) {
      isLoading.value = true; // 👉 bắt đầu loading
      _repo.streamByFloor(floor).listen((list) {
        tables.assignAll(list);
        _applyFilter();
        isLoading.value = false; // 👉 đã có data
      });
    });
    // trigger first
    currentFloor.refresh();
  }

  void _listenFilter() {
    ever<TableStatus?>(filterStatus, (_) {
      _applyFilter();
    });
  }

  void _applyFilter() {
    if (filterStatus.value == null) {
      filteredTables.assignAll(
          tables.where((t) => t.status != TableStatus.merged).toList(),
      );
    } else {
      filteredTables.assignAll(
        tables.where((t) => t.status == filterStatus.value && t.status != TableStatus.merged).toList(),
      );
    }
  }

  void setFloor(int floor) => currentFloor.value = floor;

  void setFilter(TableStatus? status) {
    filterStatus.value = status;
  }

  Future<void> setStatus(String id, TableStatus status) async {
    final oldTable = currentTable.value;
    if (oldTable != null) {
      // Tạo object mới với status mới
      currentTable.value = oldTable.copyWith(status: status);
    }

    try {
      await _repo.updateStatus(id, status);
      Get.snackbar('Chuyển trạng thái thành công', 'Đã chuyển trạng thái sang "${statusToString(status)}"');
    } catch (e) {
      // rollback nếu lỗi
      if (oldTable != null) currentTable.value = oldTable;
      print("Lỗi khi update status: $e");
    }
  }

  Future<void> merge(String idA, List<String> otherTableIds) async {
    print("THỰC HIỆN GHÉP BÀN");
    List<Map<String, dynamic>>? newMergedList = await _repo.mergeTables(idA, otherTableIds);

    if(newMergedList != null){
      setMergedListOfCurrentTable(newMergedList);
    }
    print("THỰC HIỆN GHÉP BÀN XONG");
  }

  Future<void> split(String mainTableId, List<String> targetIds) async {
    print("THỰC HIỆN TÁCH BÀN");
    List<Map<String, dynamic>>? newMergedList = await _repo.splitTable(mainTableId, targetIds);
    final isHaveOrderPending = await checkTableIsHaveOrderPending(mainTableId);

    if(newMergedList != null){
      if(!isHaveOrderPending && newMergedList.isEmpty){
        // Nếu table không có order đang pending và tách toàn bộ bàn => set status => Pending
        await _repo.updateStatus(mainTableId, TableStatus.available);
        final oldTable = currentTable.value;
        if (oldTable != null) {
          // Tạo object mới với status mới
          currentTable.value = oldTable.copyWith(status: TableStatus.available);
        }
      }

      setMergedListOfCurrentTable(newMergedList);
    }
    print("THỰC HIỆN TÁCH BÀN XONG");
  }

  Future<void> move(String id, int floor) => _repo.moveFloor(id, floor);
  Future<void> moveTable(String tableOldId, String tableNewId) => _repo.moveTable(tableOldId, tableNewId);
}
