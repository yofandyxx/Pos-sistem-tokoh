// ==========================================
// FILE: lib/presentation/providers/dashboard_provider.dart
// ==========================================
import 'package:flutter/material.dart';
import '../../data/repositories/transaction_repository.dart';

class DashboardProvider extends ChangeNotifier {
  final repo = TransactionRepository();

  int totalSales = 0;
  int totalTransaction = 0;
  List<Map<String, dynamic>> data = [];

  Future<void> load() async {
    data = await repo.getAll();
    totalSales = data.fold<int>(
      0,
      (sum, e) => sum + ((e['total'] ?? 0) as int),
    );
    totalTransaction = data.length;
    notifyListeners();
  }
}
