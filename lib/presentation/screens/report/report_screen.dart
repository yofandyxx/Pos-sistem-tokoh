// ==========================================
// FILE: lib/presentation/screens/report/report_screen.dart
// ==========================================
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../utils/pdf_service.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportState();
}

class _ReportState extends State<ReportScreen> {
  final repo = TransactionRepository();
  List<Map<String, dynamic>> data = [];

  @override
  void initState() {
    load();
    super.initState();
  }

  void load() async {
    data = await repo.getAll();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final totalAll = data.fold<num>(
      0,
      (sum, e) => sum + (e['total'] ?? 0),
    );
    return Scaffold(
      appBar: AppBar(title: const Text("Laporan Penjualan")),
      body: data.isEmpty
          ? const Center(child: Text("Belum ada data"))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ================ PIE CHART ================
                  Expanded(
                    flex: 1,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: data.asMap().entries.map((e) {
                          final value = (e.value['total'] ?? 0).toDouble();
                          final percent =
                              totalAll == 0 ? 0 : (value / totalAll * 100);
                          return PieChartSectionData(
                            value: value,
                            title: "${percent.toStringAsFixed(1)}%",
                            radius: 60,
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ==================== LIST DETAIL ====================
                  Expanded(
                    flex: 1,
                    child: ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (_, i) {
                        final t = data[i];
                        return ListTile(
                          leading: const Icon(Icons.circle),
                          title: Text(
                              "Tanggal: ${t['date'].toString().substring(0, 10)}"),
                          trailing: Text("Rp ${t['total']}"),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ==================== EXPORT PDF ====================
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text("Export Laporan PDF"),
                      onPressed: () async {
                        await PdfService.generateReport(data);
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
