/// Model untuk tabel `transaction_items`.
///
/// [productName] opsional, hanya terisi saat data diambil lewat JOIN ke
/// `products` (dipakai untuk menampilkan detail transaksi di Tahap 4).
class TransactionItemModel {
  final int? id;
  final int transactionId;
  final int productId;
  final int quantity;
  final double price;
  final double subtotal;
  final String? productName;

  const TransactionItemModel({
    this.id,
    required this.transactionId,
    required this.productId,
    required this.quantity,
    required this.price,
    required this.subtotal,
    this.productName,
  });

  factory TransactionItemModel.fromMap(Map<String, dynamic> map) {
    return TransactionItemModel(
      id: map['id'] as int?,
      transactionId: map['transaction_id'] as int,
      productId: map['product_id'] as int,
      quantity: map['quantity'] as int,
      price: (map['price'] as num).toDouble(),
      subtotal: (map['subtotal'] as num).toDouble(),
      productName: map['product_name'] as String?,
    );
  }

  /// `product_name` sengaja tidak diikutkan karena bukan kolom asli tabel.
  Map<String, dynamic> toMap({bool includeId = true}) {
    return {
      if (includeId && id != null) 'id': id,
      'transaction_id': transactionId,
      'product_id': productId,
      'quantity': quantity,
      'price': price,
      'subtotal': subtotal,
    };
  }

  @override
  String toString() => 'TransactionItemModel(productId: $productId, qty: $quantity)';
}