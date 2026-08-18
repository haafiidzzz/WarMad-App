/// Model untuk tabel `categories`.
///
/// Merepresentasikan satu kategori produk, misalnya "Makanan", "Minuman",
/// "Sembako", dsb.
class Category {
  final int? id;
  final String name;
  final String createdAt;

  const Category({
    this.id,
    required this.name,
    required this.createdAt,
  });

  /// Membuat [Category] dari baris hasil query SQLite.
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      createdAt: map['created_at'] as String,
    );
  }

  /// Mengubah objek menjadi Map agar bisa disimpan ke SQLite.
  ///
  /// `id` sengaja tidak disertakan saat insert baru (biar auto increment),
  /// tapi disertakan saat update.
  Map<String, dynamic> toMap({bool includeId = true}) {
    return {
      if (includeId && id != null) 'id': id,
      'name': name,
      'created_at': createdAt,
    };
  }

  Category copyWith({
    int? id,
    String? name,
    String? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'Category(id: $id, name: $name)';
}
