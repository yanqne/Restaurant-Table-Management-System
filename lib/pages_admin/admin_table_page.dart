import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

class AdminTablePage extends StatefulWidget {
  @override
  _AdminTablePageState createState() => _AdminTablePageState();
}

class _AdminTablePageState extends State<AdminTablePage> {
  final CollectionReference tablesRef =
      FirebaseFirestore.instance.collection('tables');

  String _searchQuery = "";
  String _filterStatus = "all"; // all, available, occupied, reserved

  /// Thêm bàn mới
  Future<void> _addTable() async {
    TextEditingController numberCtrl = TextEditingController();
    TextEditingController floorCtrl = TextEditingController();
    String selectedFloor = "1";

    final floorsList = await FirebaseFirestore.instance.collection('floors')
        .orderBy('number')
        .get();

    await showDialog(
      context: context,
      builder: (context) {
        String? errorMessage;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text("Thêm bàn mới"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(errorMessage!, style: const TextStyle(color: Colors.red)),
                    ),
                  TextField(
                    controller: numberCtrl,
                    decoration: InputDecoration(labelText: "Số bàn"),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[1-9][0-9]*')),
                    ],
                  ),
                  DropdownButtonFormField<String>(
                    value: selectedFloor,
                    decoration: InputDecoration(labelText: "Tầng"),
                    items: floorsList.docs.map((floor) {
                      return DropdownMenuItem(
                          value: floor["number"].toString(), child: Text(floor["number"].toString()));
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedFloor = value!;
                      });
                    },
                  ),
                  // TextField(
                  //   controller: floorCtrl,
                  //   decoration: InputDecoration(labelText: "Tầng"),
                  //   keyboardType: TextInputType.number,
                  //   inputFormatters: [
                  //     FilteringTextInputFormatter.allow(RegExp(r'[1-9][0-9]*')),
                  //   ],
                  // ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text("Hủy")),
              ElevatedButton(
                child: Text("Thêm"),
                onPressed: () async {
                  final int? tableNumber = int.tryParse(numberCtrl.text.trim());
                  final int? floor = int.tryParse(selectedFloor);
                  if (tableNumber == null || floor == null) {
                    setDialogState(() => errorMessage = "Vui lòng nhập số hợp lệ");
                    return;
                  }

                  // Kiểm tra trùng số bàn
                  final existing = await tablesRef
                      // .where('floor', isEqualTo: selectedFloor)
                      .where('tableNumber', isEqualTo: tableNumber)
                      .get();
                  if (existing.docs.isNotEmpty) {
                    setDialogState(() => errorMessage = "Bàn ${tableNumber} đã tồn tại");
                    return;
                  }

                  await tablesRef.add({ "tableNumber": tableNumber, "floor": floor, "status": "available", "guests": 0, "orders": [], "isDeleted": false});
                  if (mounted) Navigator.pop(context);
                },
              )
            ],
          ),
        );
      },
    );
  }

  /// Chỉnh sửa bàn
  Future _editTable(String id, int currentNumber, int currentFloor) async {
    TextEditingController numberCtrl =
    TextEditingController(text: currentNumber.toString());
    String selectedFloor = currentFloor.toString();

// Lấy danh sách tầng để chọn
    final floorsList = await FirebaseFirestore.instance
        .collection('floors')
        .orderBy('number')
        .get();

    await showDialog(
      context: context,
      builder: (context) {
        String? errorMessage;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text("Chỉnh sửa bàn"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(errorMessage!,
                        style: const TextStyle(color: Colors.red)),
                  ),
                TextField(
                  controller: numberCtrl,
                  decoration: const InputDecoration(labelText: "Số bàn"),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[1-9][0-9]*')),
                  ],
                ),
                DropdownButtonFormField(
                  value: selectedFloor,
                  decoration: const InputDecoration(labelText: "Tầng"),
                  items: floorsList.docs.map((floor) {
                    return DropdownMenuItem(
                      value: floor["number"].toString(),
                      child: Text("${floor["number"]}"),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedFloor = value!;
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Hủy")),
              ElevatedButton(
                child: const Text("Lưu"),
                onPressed: () async {
                  final int? newTableNumber =
                  int.tryParse(numberCtrl.text.trim());
                  final int? newFloor = int.tryParse(selectedFloor);

                  if (newTableNumber == null || newFloor == null) {
                    setDialogState(
                            () => errorMessage = "Vui lòng nhập số hợp lệ");
                    return;
                  }

                  // Nếu không có gì thay đổi thì bỏ qua
                  if (newTableNumber == currentNumber &&
                      newFloor == currentFloor) {
                    Navigator.pop(context);
                    return;
                  }

                  // Kiểm tra trùng số bàn (nếu thay đổi số bàn)
                  if (newTableNumber != currentNumber) {
                    final existing = await tablesRef
                        .where('tableNumber', isEqualTo: newTableNumber)
                        .get();
                    if (existing.docs.isNotEmpty) {
                      setDialogState(() => errorMessage =
                      "Bàn $newTableNumber đã tồn tại");
                      return;
                    }
                  }

                  await tablesRef.doc(id).update({
                    "tableNumber": newTableNumber,
                    "floor": newFloor,
                  });
                  if (context.mounted) Navigator.pop(context);
                },
              )
            ],
          ),
        );
      },


    );
  }

  /// Xóa bàn
  Future _deleteTable(String id) async {
    final doc = await tablesRef.doc(id).get();
    if (!doc.exists) return;
    final data = doc.data() as Map<String, dynamic>;
    if (data['status'] != 'available') {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar( const SnackBar(content: Text('Chỉ được xóa khi bàn đang Trống')), );
      return;
    }
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận"),
        content: Text("Bạn có chắc muốn xóa bàn ${data['tableNumber']} không?"),
        actions: [
          TextButton( onPressed: () => Navigator.pop(context, false), child: const Text("Hủy"), ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Xóa"),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await tablesRef.doc(id).update({"isDeleted": true});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar( const SnackBar(content: Text('Đã xóa bàn thành công')), );
      }
    }
  }

  /// Lấy danh sách bàn realtime (có filter + search)
  Stream<QuerySnapshot> _getTables() {
    return tablesRef.orderBy("tableNumber").snapshots();
  }

  String _statusVi(dynamic status) {
    switch (status) {
      case 'available':
        return 'Trống';
      case 'occupied':
        return 'Đang sử dụng';
      case 'reserved':
        return 'Đã đặt';
      case 'merged':
        return 'Bàn gộp';
      default:
        return status?.toString() ?? '';
    }
  }

  Color _statusColor(dynamic status) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'occupied':
        return Colors.red;
      case 'reserved':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.transparent,
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x00000000), Color(0x1000BCD4)],
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Column(
              children: [
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Tìm theo số bàn...",
                    hintStyle: const TextStyle(color: Colors.white),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.02),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      "all",
                      "available",
                      "occupied",
                      // "reserved"
                    ]
                        .map((f) => Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: ChoiceChip(
                                label: Text(f == "all" ? "Tất cả" : _statusVi(f)),
                                selected: _filterStatus == f,
                                onSelected: (_) {
                                  setState(() {
                                    _filterStatus = f;
                                  });
                                },
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getTables(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs.where((d) {
                  final data = d.data() as Map<String, dynamic>;
                  final matchesSearch = _searchQuery.isEmpty ||
                      data["tableNumber"].toString().contains(_searchQuery);
                  final matchesFilter = _filterStatus == "all" ||
                      data["status"] == _filterStatus;
                  return matchesSearch && matchesFilter;
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text("Không có bàn nào"));
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final table = docs[i].data() as Map<String, dynamic>;
                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        onTap: () => _editTable(
                          docs[i].id,
                          table['tableNumber'] as int,
                          table['floor'] as int,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: _statusColor(table["status"]),
                          child: Text(table["tableNumber"].toString()),
                        ),
                        title: Text("Bàn ${table['tableNumber']} - Tầng ${table['floor']}"),
                        subtitle: Text("Trạng thái: ${_statusVi(table['status'])}"),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteTable(docs[i].id),
                          tooltip: 'Xóa bàn',
                        ),

                        // trailing: Switch(
                        //   value: !(table['isDeleted'] ?? false), // nếu isDeleted = true thì OFF
                        //   activeColor: Colors.green,
                        //   inactiveThumbColor: Colors.red,
                        //   onChanged: (val) {
                        //     if (!val) {
                        //       // Nếu switch chuyển sang OFF thì xóa bàn
                        //       _deleteTable(docs[i].id);
                        //     } else {
                        //       // Nếu bật lại ON thì khôi phục bàn
                        //       tablesRef.doc(docs[i].id).update({"isDeleted": false});
                        //       if (mounted) {
                        //         ScaffoldMessenger.of(context).showSnackBar(
                        //           const SnackBar(content: Text('Đã khôi phục bàn')),
                        //         );
                        //       }
                        //     }
                        //   },
                        // ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: _addTable,
      backgroundColor: const Color(0xFF00B4DB),
      child: const Icon(Icons.add, color: Colors.white),
    ),
  );
}

}
