/// Model untuk tabel `transactions`.
///
/// PENTING: sengaja dinamai `TransactionModel`, BUKAN `Transaction`.
/// Package `sqflite` sudah punya class bernama `Transaction` (dipakai di
/// `db.transaction((txn) { ... })`), jadi kalau model ini dinamai
/// `Transaction` juga, akan bentrok persis seperti kasus `Category` vs
/// `package:flutter/foundation.dart` kemarin.
class TransactionModel {
  final int? id;
  final String invoiceNumber;
  final double total;
  final double payment;
  final double change;
  final String createdAt;

  const TransactionModel({
    this.id,
    required this.invoiceNumber,
    required this.total,
    required this.payment,
    required this.change,
    required this.createdAt,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      invoiceNumber: map['invoice_number'] as String,
      total: (map['total'] as num).toDouble(),
      payment: (map['payment'] as num).toDouble(),
      change: (map['change'] as num).toDouble(),
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap({bool includeId = true}) {
    return {
      if (includeId && id != null) 'id': id,
      'invoice_number': invoiceNumber,
      'total': total,
      'payment': payment,
      'change': change,
      'created_at': createdAt,
    };
  }

  @override
  String toString() => 'TransactionModel(invoice: $invoiceNumber, total: $total)';
}