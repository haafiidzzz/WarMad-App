import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import 'rupiah_formatter.dart';

/// Satu baris produk di dalam keranjang (dipakai di bottom sheet Kasir).
class CartItemRow extends StatelessWidget {
  final CartItem item;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  const CartItemRow({
    super.key,
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${RupiahFormatter.format(item.product.sellingPrice)} x ${item.quantity}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            icon: const Icon(Icons.remove, size: 20),
            onPressed: () => onQuantityChanged(item.quantity - 1),
          ),
          SizedBox(
            width: 32,
            child: Text(
              '${item.quantity}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ),
          IconButton.filledTonal(
            icon: const Icon(Icons.add, size: 20),
            onPressed: item.quantity >= item.product.stock
                ? null
                : () => onQuantityChanged(item.quantity + 1),
          ),
          SizedBox(
            width: 96,
            child: Text(
              RupiahFormatter.format(item.subtotal),
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 26),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}