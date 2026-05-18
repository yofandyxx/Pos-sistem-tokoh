// ==========================================
// FILE: lib/presentation/screens/user/transaction_detail_screen.dart
// ==========================================
import 'package:flutter/material.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../utils/rupiah_formatter.dart';
import '../../../utils/pdf_service.dart';

class TransactionDetailScreen extends StatefulWidget {
  final Map<String, dynamic> transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  final repo = TransactionRepository();
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    items = await repo.getDetail(widget.transaction['id']);
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final int total = (widget.transaction['total'] ?? 0) is int
        ? widget.transaction['total']
        : int.tryParse(widget.transaction['total'].toString()) ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text("Detail Transaksi")),
      body: items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ======== LIST ITEM ========
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final item = items[i];
                      return ListTile(
                        title: Text(item['name'] ?? ""),
                        subtitle: Text(
                          "${item['qty']} x ${RupiahFormatter.format(item['price'])}",
                        ),
                        trailing: Text(
                          RupiahFormatter.format(item['price'] * item['qty']),
                        ),
                      );
                    },
                  ),
                ),

                // ======== TOTAL & ACTION ========
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            RupiahFormatter.format(total),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.print),
                          label: const Text("Cetak Ulang Struk"),
                          onPressed: () async {
                            await PdfService.generateReceipt(items, total);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
