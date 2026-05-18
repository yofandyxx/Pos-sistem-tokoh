// ==========================================
// FILE: lib/data/repositories/product_repository.dart
// ==========================================
import '../database/db_helper.dart';

class ProductRepository {
  Future<void> insert(Map<String, dynamic> data) async {
    final db = await DBHelper.db;
    await db.insert('products', data);
  }

  Future<List<Map<String, dynamic>>> getAll() async {
    final db = await DBHelper.db;
    return db.query('products');
  }

  Future<Map<String, dynamic>?> getByBarcode(String barcode) async {
    final db = await DBHelper.db;
    final res = await db.query(
      'products',
      where: 'barcode=?',
      whereArgs: [barcode],
    );
    return res.isNotEmpty ? res.first : null;
  }

  Future<void> update(int id, Map<String, dynamic> data) async {
    final db = await DBHelper.db;
    await db.update('products', data, where: 'id=?', whereArgs: [id]);
  }

  Future<void> updateStock(int id, int newStock) async {
    final db = await DBHelper.db;
    await db.update(
      'products',
      {'stock': newStock},
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final db = await DBHelper.db;
    await db.delete('products', where: 'id=?', whereArgs: [id]);
  }
}