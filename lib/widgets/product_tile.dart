import 'package:flutter/material.dart';

import '../models/product.dart';
import 'rupiah_formatter.dart';

/// Satu baris/kartu produk di halaman daftar produk.
///
/// Menampilkan nama, kategori, harga jual, dan stok. Warna stok berubah
/// jadi merah kalau [Product.isStokMenipis] true.
class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ProductTile({
    super.key,
    required this.product,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stokMenipis = product.isStokMenipis;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.categoryName ?? 'Tanpa kategori', style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 2),
              Text(
                RupiahFormatter.format(product.sellingPrice),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Stok',
                  style: theme.textTheme.bodySmall,
                ),
                Text(
                  '${product.stock}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: stokMenipis ? Colors.red : Colors.green.shade700,
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 26),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}