/// Model untuk tabel `products`.
///
/// [categoryName] bersifat opsional, hanya terisi ketika data produk
/// diambil lewat query JOIN dengan tabel `categories` (dipakai untuk
/// ditampilkan di UI, bukan disimpan di tabel products).
class Product {
  final int? id;
  final int? categoryId;
  final String name;
  final String? barcode;
  final double purchasePrice;
  final double sellingPrice;
  final int stock;
  final int minimumStock;
  final String createdAt;
  final String updatedAt;
  final String? categoryName;

  const Product({
    this.id,
    this.categoryId,
    required this.name,
    this.barcode,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.stock,
    required this.minimumStock,
    required this.createdAt,
    required this.updatedAt,
    this.categoryName,
  });

  /// Apakah stok produk ini sudah di bawah atau sama dengan batas minimum.
  bool get isStokMenipis => stock <= minimumStock;

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      categoryId: map['category_id'] as int?,
      name: map['name'] as String,
      barcode: map['barcode'] as String?,
      purchasePrice: (map['purchase_price'] as num).toDouble(),
      sellingPrice: (map['selling_price'] as num).toDouble(),
      stock: map['stock'] as int,
      minimumStock: map['minimum_stock'] as int,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      categoryName: map['category_name'] as String?,
    );
  }

  /// Hanya berisi kolom-kolom yang benar-benar ada di tabel `products`.
  /// `category_name` sengaja tidak diikutkan karena itu bukan kolom asli.
  Map<String, dynamic> toMap({bool includeId = true}) {
    return {
      if (includeId && id != null) 'id': id,
      'category_id': categoryId,
      'name': name,
      'barcode': barcode,
      'purchase_price': purchasePrice,
      'selling_price': sellingPrice,
      'stock': stock,
      'minimum_stock': minimumStock,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Product copyWith({
    int? id,
    int? categoryId,
    String? name,
    String? barcode,
    double? purchasePrice,
    double? sellingPrice,
    int? stock,
    int? minimumStock,
    String? createdAt,
    String? updatedAt,
    String? categoryName,
  }) {
    return Product(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      stock: stock ?? this.stock,
      minimumStock: minimumStock ?? this.minimumStock,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      categoryName: categoryName ?? this.categoryName,
    );
  }

  @override
  String toString() => 'Product(id: $id, name: $name, stock: $stock)';
}
