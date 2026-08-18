import 'package:sqflite/sqflite.dart';

/// Menerjemahkan exception teknis (terutama dari SQLite) jadi pesan
/// Bahasa Indonesia yang bisa dipahami pemilik warung, bukan pesan error
/// mentah ala programmer (mis. "UNIQUE constraint failed: products.barcode").
String translateDbError(Object error) {
  final message = error.toString();

  if (error is DatabaseException) {
    if (error.isUniqueConstraintError()) {
      return 'Data dengan nama/kode yang sama sudah ada. Coba pakai nama atau barcode lain.';
    }
    if (error.isNotNullConstraintError()) {
      return 'Ada data wajib yang belum diisi.';
    }
    // Tidak semua versi sqflite_common punya isForeignKeyConstraintError(),
    // jadi dicek manual dari pesan errornya biar aman di berbagai versi.
    if (message.contains('FOREIGN KEY constraint failed')) {
      return 'Data ini masih terhubung dengan data lain (misalnya sudah pernah dipakai di transaksi), jadi tidak bisa dihapus atau diubah.';
    }
  }

  if (message.startsWith('Exception: ')) {
    return message.replaceFirst('Exception: ', '');
  }

  return 'Terjadi kesalahan, coba lagi.';
}