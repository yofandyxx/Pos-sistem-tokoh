// ==========================================
// FILE: lib/presentation/providers/product_provider.dart
// ==========================================
import 'package:flutter/material.dart';
import '../../data/repositories/product_repository.dart';

class ProductProvider extends ChangeNotifier {
  final repo = ProductRepository();

  List<Map<String, dynamic>> products = [];

  Future<void> load() async {
    products = await repo.getAll();
    notifyListeners();
  }

  Future<void> add(Map<String, dynamic> data) async {
    await repo.insert(data);
    await load();
  }

  Future<void> delete(int id) async {
    await repo.delete(id);
    await load();
  }
}
