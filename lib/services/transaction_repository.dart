import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/cart_item.dart';
import '../models/transaction_item_model.dart';
import '../models/transaction_model.dart';

/// Repository untuk operasi transaksi penjualan.
///
/// Bagian paling penting: [checkout] membungkus SEMUA langkah (simpan
/// transaksi, simpan item, kurangi stok) dalam satu `db.transaction()`
/// SQLite yang atomic. Kalau ada satu langkah gagal (mis. stok kurang di
/// tengah proses), seluruh operasi di-rollback otomatis — tidak ada data
/// yang "setengah tersimpan".
class TransactionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Generate nomor invoice otomatis, format: `INV-YYYYMMDD-0001`.
  /// Nomor urut dihitung dari jumlah transaksi yang sudah ada di tanggal
  /// yang sama, jadi setiap hari mulai dari 0001 lagi.
  Future<String> _generateInvoiceNumber(Transaction txn) async {
    final now = DateTime.now();
    final datePart =
        '${now.year}${_twoDigits(now.month)}${_twoDigits(now.day)}';

    final result = await txn.rawQuery(
      'SELECT COUNT(*) as total FROM transactions WHERE invoice_number LIKE ?',
      ['INV-$datePart-%'],
    );
    final countToday = Sqflite.firstIntValue(result) ?? 0;
    final sequence = (countToday + 1).toString().padLeft(4, '0');

    return 'INV-$datePart-$sequence';
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  /// Proses checkout satu transaksi lengkap dengan item-itemnya.
  ///
  /// Langkah di dalam satu database transaction (atomic):
  /// 1. Validasi stok tiap produk masih cukup.
  /// 2. Generate nomor invoice.
  /// 3. Insert baris ke `transactions`.
  /// 4. Insert semua baris ke `transaction_items`.
  /// 5. Kurangi `stock` di tabel `products`.
  ///
  /// Melempar [Exception] dengan pesan yang bisa langsung ditampilkan ke
  /// user kalau keranjang kosong, pembayaran kurang, atau stok tidak cukup.
  Future<TransactionModel> checkout({
    required List<CartItem> items,
    required double payment,
  }) async {
    if (items.isEmpty) {
      throw Exception('Keranjang masih kosong');
    }

    final total = items.fold<double>(0, (sum, item) => sum + item.subtotal);

    if (payment < total) {
      throw Exception('Jumlah pembayaran kurang dari total belanja');
    }

    final change = payment - total;
    final now = DateTime.now().toIso8601String();
    final db = await _dbHelper.database;

    late final TransactionModel result;

    await db.transaction((txn) async {
      // 1. Validasi stok — dicek ulang di dalam transaction (bukan pakai
      // data dari cart yang mungkin sudah basi) supaya konsisten.
      for (final item in items) {
        final rows = await txn.query(
          'products',
          columns: ['stock', 'name'],
          where: 'id = ?',
          whereArgs: [item.product.id],
        );

        if (rows.isEmpty) {
          throw Exception('Produk "${item.product.name}" tidak ditemukan');
        }

        final currentStock = rows.first['stock'] as int;
        if (currentStock < item.quantity) {
          throw Exception(
            'Stok "${item.product.name}" tidak mencukupi (sisa $currentStock)',
          );
        }
      }

      // 2. Generate invoice.
      final invoiceNumber = await _generateInvoiceNumber(txn);

      // 3. Simpan transaksi.
      final transactionId = await txn.insert('transactions', {
        'invoice_number': invoiceNumber,
        'total': total,
        'payment': payment,
        'change': change,
        'created_at': now,
      });

      // 4 & 5. Simpan item + kurangi stok, per produk.
      for (final item in items) {
        await txn.insert('transaction_items', {
          'transaction_id': transactionId,
          'product_id': item.product.id,
          'quantity': item.quantity,
          'price': item.product.sellingPrice,
          'subtotal': item.subtotal,
        });

        await txn.rawUpdate(
          'UPDATE products SET stock = stock - ?, updated_at = ? WHERE id = ?',
          [item.quantity, now, item.product.id],
        );
      }

      result = TransactionModel(
        id: transactionId,
        invoiceNumber: invoiceNumber,
        total: total,
        payment: payment,
        change: change,
        createdAt: now,
      );
    });

    return result;
  }

  Future<List<TransactionModel>> getAll() async {
    final db = await _dbHelper.database;
    final result = await db.query('transactions', orderBy: 'created_at DESC');
    return result.map((map) => TransactionModel.fromMap(map)).toList();
  }

  Future<TransactionModel?> getById(int id) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return TransactionModel.fromMap(result.first);
  }

  /// Ambil semua transaksi pada tanggal tertentu, terbaru dulu — dipakai
  /// halaman Riwayat Transaksi.
  Future<List<TransactionModel>> getByDate(DateTime date) async {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');

    final db = await _dbHelper.database;
    final result = await db.query(
      'transactions',
      where: 'created_at LIKE ?',
      whereArgs: ['$y-$m-$d%'],
      orderBy: 'created_at DESC',
    );
    return result.map((map) => TransactionModel.fromMap(map)).toList();
  }

  /// Ambil semua item dari satu transaksi, lengkap dengan nama produknya
  /// (lewat JOIN), untuk ditampilkan di halaman detail Riwayat (Tahap 4).
  Future<List<TransactionItemModel>> getItemsByTransactionId(
    int transactionId,
  ) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT
        ti.id AS id,
        ti.transaction_id AS transaction_id,
        ti.product_id AS product_id,
        ti.quantity AS quantity,
        ti.price AS price,
        ti.subtotal AS subtotal,
        p.name AS product_name
      FROM transaction_items ti
      LEFT JOIN products p ON p.id = ti.product_id
      WHERE ti.transaction_id = ?
    ''', [transactionId]);

    return result.map((map) => TransactionItemModel.fromMap(map)).toList();
  }
}