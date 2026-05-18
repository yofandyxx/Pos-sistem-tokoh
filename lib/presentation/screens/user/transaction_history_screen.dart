// ==========================================
// FILE: lib/presentation/screens/user/transaction_history_screen.dart
// ==========================================
import 'package:flutter/material.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../utils/rupiah_formatter.dart';
import 'transaction_detail_screen.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final repo = TransactionRepository();

  List<Map<String, dynamic>> allData = [];
  List<Map<String, dynamic>> filteredData = [];

  String keyword = "";
  String filter = "all"; // all | today | month

  @override
  void initState() {
    load();
    super.initState();
  }

  Future<void> load() async {
    allData = await repo.getAll();
    applyFilter();
  }

  void applyFilter() {
    final now = DateTime.now();

    filteredData = allData.where((item) {
      final date = DateTime.tryParse(item['date'] ?? "");
      if (date == null) return false;

      // FILTER KEYWORD
      final matchKeyword = item['id'].toString().contains(keyword) ||
          item['date'].toString().toLowerCase().contains(keyword.toLowerCase());

      // FILTER WAKTU
      bool matchDate = true;
      if (filter == "today") {
        matchDate = date.day == now.day &&
            date.month == now.month &&
            date.year == now.year;
      } else if (filter == "month") {
        matchDate = date.month == now.month && date.year == now.year;
      }

      return matchKeyword && matchDate;
    }).toList();

    setState(() {});
  }

  Widget filterButton(String title, String value) {
    final isActive = filter == value;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? Colors.blue : Colors.grey,
      ),
      onPressed: () {
        filter = value;
        applyFilter();
      },
      child: Text(title),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Riwayat Transaksi")),
      body: Column(
        children: [
          // SEARCH
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: const InputDecoration(
                hintText: "Cari transaksi...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                keyword = val;
                applyFilter();
              },
            ),
          ),

          // FILTER BUTTON
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                filterButton("Semua", "all"),
                filterButton("Hari Ini", "today"),
                filterButton("Bulan Ini", "month"),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // LIST DATA
          Expanded(
            child: filteredData.isEmpty
                ? const Center(child: Text("Tidak ada data"))
                : ListView.builder(
                    itemCount: filteredData.length,
                    itemBuilder: (_, i) {
                      final t = filteredData[i];
                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          leading: const Icon(Icons.receipt),
                          title: Text("Transaksi #${t['id']}"),
                          subtitle: Text(t['date'] ?? ""),
                          trailing: Text(
                            RupiahFormatter.format(t['total'] ?? 0),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    TransactionDetailScreen(transaction: t),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
