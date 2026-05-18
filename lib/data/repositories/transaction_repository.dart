// ==========================================
// FILE: lib/data/repositories/transaction_repository.dart
// ==========================================
import '../database/db_helper.dart';

class TransactionRepository {
  Future<void> saveTransaction(
    int total,
    List<Map<String, dynamic>> cart,
  ) async {
    final db = await DBHelper.db;

    int id = await db.insert('transactions', {
      'date': DateTime.now().toString(),
      'total': total,
    });

    for (var item in cart) {
      int productId = _toInt(item['id']);
      int qty = _toInt(item['qty']);
      int price = _toInt(item['price']);
      int stock = _toInt(item['stock']);

      // simpan detail transaksi
      await db.insert('transaction_detail', {
        'transaction_id': id,
        'product_id': productId,
        'qty': qty,
        'price': price,
      });

      // UPDATE STOK
      int newStock = stock - qty;
      await db.update(
        'products',
        {'stock': newStock},
        where: 'id=?',
        whereArgs: [productId],
      );
    }
  }

  Future<List<Map<String, dynamic>>> getAll() async {
    final db = await DBHelper.db;
    return db.query('transactions', orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> getTopProducts() async {
    final db = await DBHelper.db;
    return await db.rawQuery('''
      SELECT p.name, SUM(td.qty) as total_qty
      FROM transaction_detail td
      JOIN products p ON p.id = td.product_id
      GROUP BY td.product_id
      ORDER BY total_qty DESC
      LIMIT 5
    ''');
  }

  Future<List<Map<String, dynamic>>> getDetail(int transactionId) async {
    final db = await DBHelper.db;
    return db.rawQuery('''
      SELECT td.qty, td.price, p.name
      FROM transaction_detail td
      JOIN products p ON p.id = td.product_id
      WHERE td.transaction_id = ?
    ''', [transactionId]);
  }

  // Helper aman (hindari error num)
  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}