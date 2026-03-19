import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  static Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'products.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE products(
            id INTEGER PRIMARY KEY,
            name TEXT,
            price REAL
          )
        ''');
      },
    );
  }

  // Insert products (batch)
  static Future<void> insertProducts(List<Product> products) async {
    final db = await database;

    final batch = db.batch();
    for (var product in products) {
      batch.insert(
        'products',
        product.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  // Get all products
  static Future<List<Product>> getProducts() async {
    final db = await database;
    final maps = await db.query('products');

    return maps.map((e) => Product.fromJson(e)).toList();
  }

  // Clear table
  static Future<void> clearProducts() async {
    final db = await database;
    await db.delete('products');
  }
}