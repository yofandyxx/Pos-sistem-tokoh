// ==========================================
// FILE: lib/data/database/db_helper.dart
// ==========================================
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  static Future<Database> initDb() async {
    String path = join(await getDatabasesPath(), 'pos.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT,
            password TEXT,
            role TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE products(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            price INTEGER,
            stock INTEGER,
            image TEXT,
            barcode TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE transactions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT,
            total INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE transaction_detail(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            transaction_id INTEGER,
            product_id INTEGER,
            qty INTEGER,
            price INTEGER
          )
        ''');

        // default user
        await db.insert('users', {
          'username': 'admin',
          'password': '123',
          'role': 'admin'
        });

        await db.insert('users', {
          'username': 'user',
          'password': '123',
          'role': 'user'
        });
      },
    );
  }
}