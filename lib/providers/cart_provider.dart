import 'package:flutter/foundation.dart' hide Category;

import '../models/cart_item.dart';
import '../models/product.dart';

/// State keranjang belanja untuk halaman Kasir.
///
/// Terpisah dari [TransactionProvider] karena tanggung jawabnya beda:
/// provider ini cuma ngurus isi keranjang (belum tersimpan ke DB),
/// sedangkan TransactionProvider ngurus proses checkout ke database.
class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  int get totalQuantity => _items.fold(0, (sum, i) => sum + i.quantity);
  double get total => _items.fold(0, (sum, i) => sum + i.subtotal);

  bool addProduct(Product product, {int quantity = 1}) {
    final index = _items.indexWhere((i) => i.product.id == product.id);
    final currentQty = index >= 0 ? _items[index].quantity : 0;
    final newQty = currentQty + quantity;

    if (newQty > product.stock) return false;

    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: newQty);
    } else {
      _items.add(CartItem(product: product, quantity: newQty));
    }
    notifyListeners();
    return true;
  }

  void setQuantity(int productId, int quantity) {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index < 0) return;

    if (quantity <= 0) {
      _items.removeAt(index);
    } else {
      final maxStock = _items[index].product.stock;
      final capped = quantity > maxStock ? maxStock : quantity;
      _items[index] = _items[index].copyWith(quantity: capped);
    }
    notifyListeners();
  }

  void removeItem(int productId) {
    _items.removeWhere((i) => i.product.id == productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}