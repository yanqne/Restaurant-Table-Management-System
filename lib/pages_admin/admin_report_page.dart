import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bookingtable/services/report_service.dart';

class AdminReportPage extends StatefulWidget {
  const AdminReportPage({Key? key}) : super(key: key);

  @override
  State<AdminReportPage> createState() => _AdminReportPageState();
}

class _AdminReportPageState extends State<AdminReportPage> with SingleTickerProviderStateMixin {
  final ReportService reportService = ReportService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final year = 2025;
    final month = 8;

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
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// Doanh thu tổng
            FutureBuilder<int>(
              future: reportService.getTotalRevenue(),
              builder: (context, snapshot) {
                return _buildSummaryCard("💰 Doanh thu tổng",
                    snapshot.hasData ? "${snapshot.data} đ" : "...");
              },
            ),

            const SizedBox(height: 16),

            /// Số hóa đơn + AOV
            Row(
              children: [
                Expanded(
                  child: FutureBuilder<int>(
                    future: reportService.getOrderCount(),
                    builder: (context, snapshot) {
                      return _buildSummaryCard("Số hóa đơn",
                          snapshot.hasData ? "${snapshot.data}" : "...");
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FutureBuilder<double>(
                    future: reportService.getAOV(),
                    builder: (context, snapshot) {
                      return _buildSummaryCard("AOV",
                          snapshot.hasData ? "${snapshot.data!.toStringAsFixed(0)} đ" : "...");
                    },
                  ),
                ),
              ],
            ),



            const SizedBox(height: 16),

            /// Chart Doanh thu (dùng FutureBuilder cho từng tab)
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 3,
              child: Column(
                children: [
              TabBar(
                    controller: _tabController,
                labelColor: Color(0xFF00B4DB),
                unselectedLabelColor: Colors.grey,
                indicatorColor: Color(0xFF00B4DB),
                    tabs: const [
                      Tab(text: "Theo ngày"),
                      Tab(text: "Theo tuần"),
                      Tab(text: "Theo tháng"),
                      Tab(text: "Theo năm"),
                      Tab(text: "Theo giờ"),
                    ],
                  ),
                  SizedBox(
                    height: 300,
                    child: TabBarView(
                      controller: _tabController,
                      children: [

                        /// Theo ngày
                        FutureBuilder<Map<String, int>>(
                          future: reportService.getRevenueByDay(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: _buildChartCard("📅 Doanh thu theo ngày", snapshot.data!),
                            );
                          },
                        ),

                        /// Theo tuần
                        FutureBuilder<Map<String, int>>(
                          future: reportService.getRevenueByWeek(year: year, month: month),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: _buildChartCard("📈 Doanh thu theo tuần", snapshot.data!),
                            );
                          },
                        ),

                        /// Theo tháng
                        FutureBuilder<Map<String, int>>(
                          future: reportService.getRevenueByMonth(year: year),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: _buildChartCard("📆 Doanh thu theo tháng $year", snapshot.data!, isMonth: true),
                            );
                          },
                        ),

                        /// Theo năm
                        FutureBuilder<Map<String, int>>(
                          future: reportService.getRevenueByYear(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: _buildChartCard("📊 Doanh thu theo năm", snapshot.data!),
                            );
                          },
                        ),

                        /// Theo giờ
                        FutureBuilder<Map<int, int>>(
                          future: reportService.getOrderCountByHour(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: _buildChartCard(
                                "⏰ Đơn theo giờ",
                                snapshot.data!.map((k, v) => MapEntry(k.toString(), v)),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// Top items
            FutureBuilder<List<Map<String, dynamic>>>(
              future: reportService.getTopItems(top: 10),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                return _buildBestSellingCard(snapshot.data!);
              },
            ),

            const SizedBox(height: 16),

    


            const SizedBox(height: 16),

            /// Payment method ratio
            FutureBuilder<Map<String, int>>(
              future: reportService.getPaymentMethodRatio(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                return _buildChartCard("💳 Tỷ trọng phương thức thanh toán", snapshot.data!);
              },
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 22, color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(String title, Map<String, int> data, {bool isMonth = false}) {
    final keys = data.keys.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              gridData: FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() < keys.length) {
                        return Text(keys[value.toInt()], style: const TextStyle(fontSize: 12));
                      }
                      return const SizedBox();
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      if (value % 1000 == 0) {
                        return Text("${value ~/ 1000}K", style: const TextStyle(fontSize: 10));
                      }
                      return Text(value.toInt().toString(), style: const TextStyle(fontSize: 10));
                    },
                    reservedSize: 32,
                  ),
                ),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              barGroups: List.generate(keys.length, (index) {
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: data[keys[index]]!.toDouble(),
                      color: Colors.blueAccent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBestSellingCard(List<Map<String, dynamic>> items) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("🔥 Món bán chạy", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Column(
              children: items.map((item) {
                return ListTile(
                  leading: const Icon(Icons.fastfood, color: Colors.orange),
                  title: Text(item['name']),
                  trailing: Text("SL: ${item['quantity']}",
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}