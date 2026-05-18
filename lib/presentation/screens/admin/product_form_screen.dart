// ==========================================
// FILE: lib/presentation/screens/admin/product_form_screen.dart
// ==========================================
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:io';

import '../../../data/repositories/product_repository.dart';

class ProductFormScreen extends StatefulWidget {
  final Map<String, dynamic>? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductFormScreen> {
  final name = TextEditingController();
  final price = TextEditingController();
  final stock = TextEditingController();
  final barcodeController = TextEditingController();

  final repo = ProductRepository();

  String? imagePath;
  String? barcode;
  bool isScanning = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      name.text = widget.product!['name'] ?? "";
      price.text = widget.product!['price'].toString();
      stock.text = widget.product!['stock'].toString();
      imagePath = widget.product!['image'];
      barcode = widget.product!['barcode'];
      barcodeController.text = barcode ?? "";
    }
  }

  @override
  void dispose() {
    name.dispose();
    price.dispose();
    stock.dispose();
    barcodeController.dispose();
    super.dispose();
  }

  // ============= FOTO =============
  Future pickImage(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source);
    if (!mounted) return;
    if (picked != null) {
      setState(() => imagePath = picked.path);
    }
  }

  // ============= SCAN =============
  void scanBarcode() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text("Scan Barcode")),
          body: MobileScanner(
            onDetect: (barcodeCapture) {
              if (isScanning) return;
              final barcodes = barcodeCapture.barcodes;
              if (barcodes.isEmpty) return;
              isScanning = true;
              final String code = barcodes.first.rawValue ?? "";
              Navigator.pop(context);
              setState(() {
                barcode = code;
                barcodeController.text = code;
              });
              Future.delayed(const Duration(seconds: 2), () {
                isScanning = false;
              });
            },
          ),
        ),
      ),
    );
  }

  // ============= SIMPAN =============
  void save() async {
    if (name.text.isEmpty || price.text.isEmpty || stock.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi")),
      );
      return;
    }

    final data = {
      'name': name.text,
      'price': int.tryParse(price.text) ?? 0,
      'stock': int.tryParse(stock.text) ?? 0,
      'image': imagePath,
      'barcode': barcodeController.text,
    };

    if (widget.product == null) {
      await repo.insert(data);
    } else {
      await repo.update(widget.product!['id'], data);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  // =============== UI ===============
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product == null ? "Tambah Produk" : "Edit Produk",
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ===== NAMA =====
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: "Nama Produk",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            // ===== Harga =====
            TextField(
              controller: price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Harga",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            // ===== STOK =====
            TextField(
              controller: stock,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Stok",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // ============== FOTO ==============
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.camera_alt),
                  label: const Text("Kamera"),
                  onPressed: () => pickImage(ImageSource.camera),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.photo),
                  label: const Text("Gallery"),
                  onPressed: () => pickImage(ImageSource.gallery),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(File(imagePath!), height: 120),
              ),
            const SizedBox(height: 15),

            // ============== BARCODE ==============
            TextField(
              controller: barcodeController,
              decoration: const InputDecoration(
                labelText: "Kode Barcode (Manual)",
                border: OutlineInputBorder(),
              ),
              onChanged: (val) => barcode = val,
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: scanBarcode,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text("Scan Barcode"),
            ),
            const SizedBox(height: 10),
            Text(
              barcodeController.text.isEmpty
                  ? "Belum ada barcode"
                  : barcodeController.text,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // ================== SIMPAN ==================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: save,
                child: const Text("Simpan"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
