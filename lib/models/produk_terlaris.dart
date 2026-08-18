/// Hasil query "produk terlaris" — bukan dari satu tabel, tapi agregat
/// (SUM/JOIN) dari `transaction_items` + `products`, dipakai di halaman
/// Laporan.
class ProdukTerlaris {
  final int productId;
  final String productName;
  final int totalQuantity;
  final double totalOmzet;

  const ProdukTerlaris({
    required this.productId,
    required this.productName,
    required this.totalQuantity,
    required this.totalOmzet,
  });

  factory ProdukTerlaris.fromMap(Map<String, dynamic> map) {
    return ProdukTerlaris(
      productId: map['product_id'] as int,
      productName: map['product_name'] as String,
      totalQuantity: (map['total_quantity'] as num).toInt(),
      totalOmzet: (map['total_omzet'] as num).toDouble(),
    );
  }
}