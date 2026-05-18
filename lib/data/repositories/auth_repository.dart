// ==========================================
// FILE: lib/data/repositories/auth_repository.dart
// ==========================================
import '../database/db_helper.dart';

class AuthRepository {
  Future<Map<String, dynamic>?> login(String username, String password) async {
    final db = await DBHelper.db;

    final result = await db.query(
      'users',
      where: 'username=? AND password=?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) return result.first;
    return null;
  }
}
