import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

/// Repository untuk tabel `settings` (key-value sederhana).
class SettingsRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<String?> get(String key) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return result.first['value'] as String?;
  }

  Future<void> set(String key, String value) async {
    final db = await _dbHelper.database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, String>> getAll() async {
    final db = await _dbHelper.database;
    final result = await db.query('settings');
    return {
      for (final row in result) row['key'] as String: (row['value'] as String?) ?? '',
    };
  }
}