import 'package:flutter/material.dart';
import 'package:flutter_bookingtable/client/controllers/TableController.dart';
import 'package:flutter_bookingtable/client/data/models/Table.dart';
import 'package:flutter_bookingtable/client/data/models/TableStatus.dart';
import 'package:flutter_bookingtable/client/routes/app_routes.dart';
import 'package:get/get.dart';

class TableDetailScreen extends StatefulWidget {
  const TableDetailScreen({super.key});

  @override
  State<TableDetailScreen> createState() => _TableDetailScreenState();
}

class _TableDetailScreenState extends State<TableDetailScreen> {
  late final TableController ctrl;
  late final RestaurantTable table;

  @override
  void initState() {
    super.initState();
    ctrl = Get.find<TableController>();
    table = Get.arguments as RestaurantTable;
    ctrl.setCurrentTable(table);
  }

  @override
  Widget build(BuildContext context) {
    final RestaurantTable table = Get.arguments as RestaurantTable;
    final ctrl = Get.find<TableController>();

    ctrl.setCurrentTable(table);

    /// 👉 Chọn bàn để chuyển
    Future<void> _pickMove() async {
      final otherIds = await Get.bottomSheet<List<String>>(
        _SelectTablesBottomSheet(
            head: "Chọn bàn để chuyển",
            multiSelect: false,
            excludeId: table.id,
            onSubmit: (tableId, mergedListId) async {
              await ctrl.moveTable(tableId, mergedListId.first);

              // Get.snackbar('Ghép bàn', 'Đã ghép với ${mergedListId.length} bàn');
            }
        ),
        isScrollControlled: true,
        isDismissible: true,
        enableDrag: true,
        backgroundColor: Colors.transparent,
      );

      if (otherIds != null && otherIds.isNotEmpty) {
        // await ctrl.merge(table.id, otherIds);
        final newTable = await ctrl.getTableById(otherIds.first);
        Get.back();
        Get.snackbar('Chuyển bàn', 'Đã chuyển bàn thành công');
        await Get.toNamed(AppRoutes.tableDetail, arguments: newTable);
      }
    }

    /// 👉 Chọn nhiều bàn để merge
    Future<void> _pickMerge() async {
      final otherIds = await Get.bottomSheet<List<String>>(
        _SelectTablesBottomSheet(
            head: "Chọn bàn để ghép",
            excludeId: table.id,
            onSubmit: (tableId, mergedListId) async {
              await ctrl.merge(tableId, mergedListId);
              // Get.snackbar('Ghép bàn', 'Đã ghép với ${mergedListId.length} bàn');
            }
        ),
        isScrollControlled: true,
      );
      if (otherIds != null && otherIds.isNotEmpty) {
        // await ctrl.merge(table.id, otherIds);
        Get.snackbar('Ghép bàn', 'Đã ghép với ${otherIds.length} bàn');
      }
    }

    /// 👉 Chọn bàn để tách từ mergedWith
    Future<void> _pickSplit() async {
      final mainTable = ctrl.currentTable.value;
      if(mainTable == null) return;
      if (table.mergedWith.isEmpty) {
        Get.snackbar("Tách bàn", "Bàn này chưa merge bàn nào");
        return;
      }
      final splitIds = await Get.bottomSheet<List<String>>(
        _SelectMergedTablesBottomSheet(
            head: "Chọn bàn để tách",
            mergedWith: mainTable.mergedWith,
            onSubmit: (splitIds) async {
              await ctrl.split(mainTable.id, splitIds);
              // Get.snackbar('Ghép bàn', 'Đã ghép với ${mergedListId.length} bàn');
            },
        ),
        isScrollControlled: true,
      );
      if (splitIds != null && splitIds.isNotEmpty) {
        // await ctrl.split(mainTable.id, splitIds);
        Get.snackbar('Tách bàn', 'Đã tách ${splitIds.length} bàn');
      }
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Obx(() {
          final table = ctrl.currentTable.value;
          if (table == null) {
            return AppBar(title: Text("Chưa chọn bàn"));
          }

          return AppBar(
            title: Text(
              ctrl.isMergeTable.value
                  ? 'Bàn ghép: ${table.tableNumber} + ${table.mergedWith.map((t) => t["tableNumber"]).join(" + ")}'
                  : 'Bàn số: ${table.tableNumber}',
            ),
          );
        })
      ),
      // appBar: AppBar(title: Text(isMergeTable
      //     ? 'Bàn ghép: ' + table.tableNumber.toString() + " + " + table.mergedWith.map((t) => t["tableNumber"]).join(" + ")
      //     : 'Bàn số: ${table.tableNumber.toString()}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx((){
          return Wrap(
            alignment: WrapAlignment.center,
            runAlignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 16,
            spacing: 16,
            children: [
              ActionButton(
                  icon: Icons.shopping_bag_outlined,
                  label: 'Gọi món',
                  onTap: () async {
                    /* TODO: mở màn order */
                     final result = await Get.toNamed(AppRoutes.order, arguments: table);
                     if(result != null && result["isTableHaveOrderPending"] == true){
                       ctrl.isHaveOrderPending.value = true;
                     }
                  }
              ),
              ActionButton(
                  icon: Icons.shopping_bag_outlined,
                  label: 'Quản lý đơn',
                  onTap: () async {
                    /* TODO: mở màn order management */
                    Get.toNamed(AppRoutes.orderManagement, arguments: table);
                  }
              ),
              ActionButton(icon: Icons.join_full, label: 'Ghép bàn', onTap: _pickMerge),
              if(ctrl.isMergeTable.value) ActionButton(icon: Icons.call_split, label: 'Tách bàn', onTap: _pickSplit),
              if(ctrl.isHaveOrderPending.value) ActionButton(icon: Icons.swap_horiz, label: 'Chuyển bàn', onTap: _pickMove),
              ActionButton(icon: Icons.swap_vert, label: 'Chuyển tầng', onTap: () async {
                final f = await _pickFloor(ctrl.getFloor, table.floor);
                if (f != null) {
                  await ctrl.move(table.id, f);
                  Get.snackbar('Chuyển tầng', 'Chuyển đến tầng $f');
                }
              }),
              // ActionButton(icon: Icons.flag, label: 'Cập nhật trạng thái', onTap: () async {
              //   final current = ctrl.currentTable.value;
              //   if (current == null) return;
              //
              //   final picked = await _pickStatus(current.status);
              //   if (picked == null) return;
              //
              //   // Chỉ cho phép chuyển từ đang phục vụ -> bàn trống khi không còn đơn
              //   final isTryingToEmpty = picked == TableStatus.available;
              //   final isCurrentlyServing = current.status == TableStatus.occupied;
              //   final hasOrders = ctrl.isHaveOrderPending.value == true;
              //
              //   if (isCurrentlyServing && isTryingToEmpty && hasOrders) {
              //     Get.snackbar(
              //       'Không thể cập nhật',
              //       'Bàn vẫn còn đơn. Hãy hoàn tất hoặc xóa hết đơn trước khi trả bàn trống.',
              //       backgroundColor: Colors.red.shade100,
              //     );
              //     return;
              //   }
              //
              //   await ctrl.setStatus(table.id, picked);
              // }),
            ],
          );
        }),
      ),
    );
  }

  Future<int?> _pickFloor(Stream<List<Floor>> Function() streamGetFloor, int currentFloor) async {
    return await Get.dialog<int>(AlertDialog(
      title: const Text('Chọn tầng'),
      content: StreamBuilder(
          stream: streamGetFloor(),
          builder: (context, snapshot){
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("Chưa có dữ liệu của Tầng!"));
            }

            final floors = snapshot.data!;

            return Column(mainAxisSize: MainAxisSize.min, children: floors.map((floor){
              return ListTile(
                title: Text("Tầng ${floor.number}"),
                enabled: floor.number != currentFloor,
                onTap: floor.number == currentFloor ? null : () => Get.back(result: floor.number),
              );
            }).toList());
          }
      ),
    ));
  }

  Future<TableStatus?> _pickStatus(TableStatus currentStatus) async {
    return await Get.dialog<TableStatus>(AlertDialog(
      title: const Text('Chọn trạng thái'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
            title: const Text('Bàn trống'),
            enabled: currentStatus != TableStatus.available,
            onTap: currentStatus == TableStatus.available ? null : () => Get.back(result: TableStatus.available
            )),
        // ListTile(title: const Text('Chờ phục vụ'), onTap: () => Get.back(result: TableStatus.waiting)),
        ListTile(
            title: const Text('Đang phục vụ'),
            enabled: currentStatus != TableStatus.occupied,
            onTap: currentStatus == TableStatus.occupied ? null : () => Get.back(result: TableStatus.occupied
            )),
      ]),
    ));
  }
}

class ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Future<void> Function() onTap;

  const ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    Key? key,
  }) : super(key: key);

  @override
  State<ActionButton> createState() => _ActionButtonState();
}
class _ActionButtonState extends State<ActionButton> {
  bool isSubmit = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 120,
      child: ElevatedButton(
        onPressed: isSubmit
            ? null
            : () async {
          setState(() => isSubmit = true);
          await widget.onTap();
          if (mounted) setState(() => isSubmit = false);
        },
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            isSubmit
                ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : Icon(widget.icon, size: 36),
            const SizedBox(height: 8),
            Text(widget.label),
          ],
        ),
      ),
    );
  }
}

/// 👉 Chọn nhiều bàn để merge
class _SelectTablesBottomSheet extends StatefulWidget {
  final String excludeId;
  final Future<Null> Function(String tableId, List<String> otherIds) onSubmit;
  final bool multiSelect;
  final String head;
  const _SelectTablesBottomSheet(
      {
        required this.excludeId,
        required this.onSubmit,
        this.multiSelect = true,
        this.head = "",
      });

  @override
  State<_SelectTablesBottomSheet> createState() =>
      _SelectTablesBottomSheetState();
}

class _SelectTablesBottomSheetState extends State<_SelectTablesBottomSheet> {
  final selected = <String>{};
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<TableController>();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Obx(() {
        final items = ctrl.tables.where((t) =>
        t.id != widget.excludeId &&
            t.status == TableStatus.available &&
            t.status != TableStatus.merged &&
            t.status != TableStatus.occupied &&
            t.mergedWith.isEmpty).toList();

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ==== Title + nút đóng ====
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.head,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final t = items[i];
                  final isSelected = selected.contains(t.id);
                  return ListTile(
                    title: Text("Bàn ${t.tableNumber}"),
                    trailing:  widget.multiSelect
                        ? Checkbox(
                      value: isSelected,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            selected.add(t.id);
                          } else {
                            selected.remove(t.id);
                          }
                        });
                      },
                    ) : Radio<String>(
                      value: t.id,
                      groupValue: selected.isEmpty ? null : selected.first,
                      onChanged: (val) {
                        setState(() {
                          selected
                            ..clear()
                            ..add(val!);
                        });
                      },
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: selected.isEmpty || isLoading
                  ? null
                  : () async {
                setState(() => isLoading = true);
                try {
                  await widget.onSubmit(widget.excludeId, selected.toList());
                  Get.back(result: selected.toList());
                } finally {
                  if (mounted) {
                    setState(() => isLoading = false);
                  }
                }
              },
              child: isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Text("Xác nhận"),
            ),
          ],
        );
      }),
    );
  }
}

/// 👉 Chọn bàn trong mergedWith để tách
class _SelectMergedTablesBottomSheet extends StatefulWidget {
  final List<Map<String, dynamic>> mergedWith;
  final Future<Null> Function(List<String> splitsId) onSubmit;
  final String head;
  const _SelectMergedTablesBottomSheet({
    required this.mergedWith,
    required this.onSubmit,
    this.head = "",
  });

  @override
  State<_SelectMergedTablesBottomSheet> createState() =>
      _SelectMergedTablesBottomSheetState();
}

class _SelectMergedTablesBottomSheetState
    extends State<_SelectMergedTablesBottomSheet> {
  final selected = <String>{};
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ==== Title + nút đóng ====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.head,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Get.back(),
              ),
            ],
          ),
          Expanded(
            child: ListView.separated(
              itemCount: widget.mergedWith.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final t = widget.mergedWith[i];
                final isSelected = selected.contains(t["id"]);
                return ListTile(
                  title: Text("Bàn ${t["tableNumber"]}"),
                  // subtitle: Text('Tầng ${t["floor"]} • Ghế ${t["seats"]}'),
                  trailing: Checkbox(
                    value: isSelected,
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          selected.add(t["id"]);
                        } else {
                          selected.remove(t["id"]);
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),
          ElevatedButton(
            onPressed: selected.isEmpty
                ? null
                : () async {
              setState(() => isLoading = true);
              try {
                await widget.onSubmit(selected.toList());
                Get.back(result: selected.toList());
              } finally {
                if (mounted) {
                  setState(() => isLoading = false);
                }
              }
            },
            child: isLoading
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Text("Xác nhận"),
          )
        ],
      ),
    );
  }
}
