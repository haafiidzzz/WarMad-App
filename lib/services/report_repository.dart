import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/produk_terlaris.dart';

/// Repository khusus query agregat (SUM, COUNT, JOIN) untuk Dashboard dan
/// halaman Laporan.
class ReportRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  String _dateOnly(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<double> omzetOnDate(DateTime date) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(total), 0) as omzet FROM transactions WHERE created_at LIKE ?',
      ['${_dateOnly(date)}%'],
    );
    return (result.first['omzet'] as num).toDouble();
  }

  Future<int> transactionCountOnDate(DateTime date) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM transactions WHERE created_at LIKE ?',
      ['${_dateOnly(date)}%'],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> totalBarangTerjualOnDate(DateTime date) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(ti.quantity), 0) as total
      FROM transaction_items ti
      INNER JOIN transactions t ON t.id = ti.transaction_id
      WHERE t.created_at LIKE ?
    ''', ['${_dateOnly(date)}%']);
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<ProdukTerlaris>> produkTerlarisOnDate(
    DateTime date, {
    int limit = 10,
  }) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT
        p.id AS product_id,
        p.name AS product_name,
        SUM(ti.quantity) AS total_quantity,
        SUM(ti.subtotal) AS total_omzet
      FROM transaction_items ti
      INNER JOIN transactions t ON t.id = ti.transaction_id
      INNER JOIN products p ON p.id = ti.product_id
      WHERE t.created_at LIKE ?
      GROUP BY p.id
      ORDER BY total_quantity DESC
      LIMIT ?
    ''', ['${_dateOnly(date)}%', limit]);

    return result.map((map) => ProdukTerlaris.fromMap(map)).toList();
  }
}