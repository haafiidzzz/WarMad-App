import '../database/database_helper.dart';
import '../models/category.dart';

/// Repository untuk operasi CRUD tabel `categories`.
///
/// Semua query pakai parameterized query (`?` placeholder) supaya aman
/// dari SQL injection dan sesuai best practice sqflite.
class CategoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Category>> getAll() async {
    final db = await _dbHelper.database;
    final result = await db.query('categories', orderBy: 'name ASC');
    return result.map((map) => Category.fromMap(map)).toList();
  }

  Future<Category?> getById(int id) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return Category.fromMap(result.first);
  }

  Future<int> insert(Category category) async {
    final db = await _dbHelper.database;
    return db.insert('categories', category.toMap(includeId: false));
  }

  Future<int> update(Category category) async {
    final db = await _dbHelper.database;
    return db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
