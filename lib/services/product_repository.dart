import '../database/database_helper.dart';
import '../models/product.dart';
import 'package:sqflite/sqflite.dart';

/// Repository untuk operasi CRUD tabel `products`.
///
/// Query SELECT menggunakan LEFT JOIN ke `categories` supaya UI bisa
/// langsung menampilkan nama kategori tanpa query terpisah per produk.
class ProductRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  static const String _selectWithCategory = '''
    SELECT
      p.id AS id,
      p.category_id AS category_id,
      p.name AS name,
      p.barcode AS barcode,
      p.purchase_price AS purchase_price,
      p.selling_price AS selling_price,
      p.stock AS stock,
      p.minimum_stock AS minimum_stock,
      p.created_at AS created_at,
      p.updated_at AS updated_at,
      c.name AS category_name
    FROM products p
    LEFT JOIN categories c ON c.id = p.category_id
  ''';

  Future<List<Product>> getAll() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('$_selectWithCategory ORDER BY p.name ASC');
    return result.map((map) => Product.fromMap(map)).toList();
  }

  /// Cari produk berdasarkan nama ATAU barcode (dipakai di halaman Produk
  /// maupun nanti di halaman Kasir).
  Future<List<Product>> search(String keyword) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      '$_selectWithCategory WHERE p.name LIKE ? OR p.barcode LIKE ? ORDER BY p.name ASC',
      ['%$keyword%', '%$keyword%'],
    );
    return result.map((map) => Product.fromMap(map)).toList();
  }

  Future<Product?> getById(int id) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      '$_selectWithCategory WHERE p.id = ? LIMIT 1',
      [id],
    );
    if (result.isEmpty) return null;
    return Product.fromMap(result.first);
  }

  Future<Product?> getByBarcode(String barcode) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      '$_selectWithCategory WHERE p.barcode = ? LIMIT 1',
      [barcode],
    );
    if (result.isEmpty) return null;
    return Product.fromMap(result.first);
  }

  Future<List<Product>> getStokMenipis() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      '$_selectWithCategory WHERE p.stock <= p.minimum_stock ORDER BY p.stock ASC',
    );
    return result.map((map) => Product.fromMap(map)).toList();
  }

  /// Jumlah total produk terdaftar — dipakai kartu statistik di Dashboard.
  Future<int> count() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as total FROM products');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> insert(Product product) async {
    final db = await _dbHelper.database;
    return db.insert('products', product.toMap(includeId: false));
  }

  Future<int> update(Product product) async {
    final db = await _dbHelper.database;
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  /// Update stok saja (dipakai di Tahap 2/3 untuk transaksi & manajemen
  /// stok manual), sudah disiapkan dari sekarang biar repository stabil.
  Future<int> updateStock(int productId, int newStock, String updatedAt) async {
    final db = await _dbHelper.database;
    return db.update(
      'products',
      {'stock': newStock, 'updated_at': updatedAt},
      where: 'id = ?',
      whereArgs: [productId],
    );
  }
}
