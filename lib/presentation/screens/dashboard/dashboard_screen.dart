// ==========================================
// FILE: lib/presentation/screens/dashboard/dashboard_screen.dart
// ==========================================
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../data/repositories/transaction_repository.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final repo = TransactionRepository();

  List<Map<String, dynamic>> transactions = [];
  List<Map<String, dynamic>> topProducts = [];

  @override
  void initState() {
    loadData();
    super.initState();
  }

  Future<void> loadData() async {
    transactions = await repo.getAll();
    topProducts = await repo.getTopProducts();
    if (!mounted) return;
    setState(() {});
  }

  List<FlSpot> getChartData() {
    return List.generate(transactions.length, (i) {
      return FlSpot(
        i.toDouble(),
        (transactions[i]['total'] ?? 0).toDouble(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard Analytics"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // GRAFIK PENJUALAN
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Grafik Penjualan",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: getChartData(),
                      isCurved: true,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // PRODUK TERLARIS
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Produk Terlaris",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            ...topProducts.map((p) {
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.star, color: Colors.orange),
                  title: Text(p['name']),
                  trailing: Text("Terjual: ${p['total_qty']}"),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
