// ==========================================
// FILE: lib/presentation/screens/user/cart_screen.dart
// ==========================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/transaction_provider.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../utils/rupiah_formatter.dart';
import '../../../utils/pdf_service.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    final repo = TransactionRepository();

    return Scaffold(
      appBar: AppBar(title: const Text("Keranjang")),
      body: provider.cart.isEmpty
          ? const Center(child: Text("Keranjang kosong"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: provider.cart.length,
                    itemBuilder: (_, i) {
                      final item = provider.cart[i];
                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          title: Text(item['name'] ?? ""),
                          subtitle: Text(
                            "${RupiahFormatter.format(item['price'])} x ${item['qty']}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // - KURANG
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: () {
                                  provider.decreaseQty(i);
                                },
                              ),
                              Text(item['qty'].toString()),
                              // - TAMBAH
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () {
                                  provider.increaseQty(i);
                                },
                              ),
                            ],
                          ),
                          onLongPress: () {
                            provider.removeItem(i);
                          },
                        ),
                      );
                    },
                  ),
                ),
                // ==================== TOTAL ====================
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total:",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        RupiahFormatter.format(provider.total),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // ==================== CHECKOUT ====================
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final cartData = provider.cart
                            .map((item) => Map<String, dynamic>.from(item))
                            .toList();
                        final total = provider.total;

                        // Simpan transaksi
                        await repo.saveTransaction(total, cartData);
                        // Generate & Share PDF
                        await PdfService.generateReceipt(cartData, total);
                        // Clear cart
                        provider.clear();

                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Transaksi berhasil & struk dikirim"),
                          ),
                        );
                        Navigator.pop(context);
                      },
                      child: const Text("Checkout"),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
