// ==========================================
// FILE: lib/presentation/screens/user/kasir_screen.dart
// ==========================================
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../providers/transaction_provider.dart';
import '../../../data/repositories/product_repository.dart';
import 'cart_screen.dart';

class KasirScreen extends StatefulWidget {
  const KasirScreen({super.key});

  @override
  State<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends State<KasirScreen> {
  final repo = ProductRepository();
  final codeController = TextEditingController();

  bool isScanning = false;

  // ================== SCAN / INPUT HANDLER ==================
  void _handleScan(String code) async {
    if (isScanning) return;
    isScanning = true;

    final product = await repo.getByBarcode(code);
    if (!mounted) {
      isScanning = false;
      return;
    }

    // Produk tidak ditemukan
    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Produk tidak ditemukan")),
      );
      isScanning = false;
      return;
    }

    int stock = (product['stock'] ?? 0) as int;

    // Stok habis
    if (stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Stok habis!")),
      );
      isScanning = false;
      return;
    }

    // Tambah ke cart
    Provider.of<TransactionProvider>(context, listen: false).addToCart(product);

    // ====== POPUP SUKSES ======
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Sukses"),
        content: Text("${product['name']} ditambahkan ke keranjang"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );

    isScanning = false;
  }

  // ====== INPUT MANUAL ======
  void _handleManualInput() {
    final code = codeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Masukkan kode barcode")),
      );
      return;
    }
    _handleScan(code);
    codeController.clear();
  }

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kasir"),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // ================== INPUT MANUAL ==================
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: codeController,
                    decoration: const InputDecoration(
                      labelText: "Kode Barcode",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _handleManualInput,
                  child: const Text("Tambah"),
                ),
              ],
            ),
          ),

          // ================== SCANNER ==================
          Expanded(
            child: MobileScanner(
              onDetect: (barcodeCapture) {
                if (isScanning) return;
                final barcodes = barcodeCapture.barcodes;
                if (barcodes.isEmpty) return;
                final code = barcodes.first.rawValue ?? "";
                _handleScan(code);
              },
            ),
          ),
        ],
      ),
    );
  }
}
