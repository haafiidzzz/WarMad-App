import 'product.dart';

/// Merepresentasikan satu baris di keranjang belanja (belum tersimpan
/// ke database). Dipakai oleh logic checkout di Tahap 2, dan nanti oleh
/// UI Kasir di Tahap 3.
class CartItem {
  final Product product;
  final int quantity;

  const CartItem({
    required this.product,
    required this.quantity,
  });

  double get subtotal => product.sellingPrice * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  String toString() => 'CartItem(${product.name} x$quantity)';
}