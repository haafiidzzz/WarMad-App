import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/product_repository.dart';
import '../utils/db_error_translator.dart';

/// Provider untuk state daftar produk.
///
/// Halaman (UI) tidak pernah bicara langsung ke [ProductRepository];
/// semua lewat provider ini supaya logic "apa yang terjadi setelah data
/// berubah" (reload, notifyListeners, dsb) terpusat di satu tempat.
class ProductProvider extends ChangeNotifier {
  final ProductRepository _repository = ProductRepository();

  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchKeyword = '';

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchKeyword => _searchKeyword;

  /// Memuat seluruh produk (atau hasil pencarian jika [_searchKeyword] terisi).
  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_searchKeyword.trim().isEmpty) {
        _products = await _repository.getAll();
      } else {
        _products = await _repository.search(_searchKeyword.trim());
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat produk: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> search(String keyword) async {
    _searchKeyword = keyword;
    await loadProducts();
  }

  Future<bool> addProduct({
    required String name,
    int? categoryId,
    String? barcode,
    required double purchasePrice,
    required double sellingPrice,
    required int stock,
    required int minimumStock,
  }) async {
    try {
      final now = DateTime.now().toIso8601String();
      final product = Product(
        categoryId: categoryId,
        name: name.trim(),
        barcode: (barcode == null || barcode.trim().isEmpty) ? null : barcode.trim(),
        purchasePrice: purchasePrice,
        sellingPrice: sellingPrice,
        stock: stock,
        minimumStock: minimumStock,
        createdAt: now,
        updatedAt: now,
      );
      await _repository.insert(product);
      await loadProducts();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah produk: ${translateDbError(e)}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(Product existing, {
    required String name,
    int? categoryId,
    String? barcode,
    required double purchasePrice,
    required double sellingPrice,
    required int stock,
    required int minimumStock,
  }) async {
    try {
      final updated = existing.copyWith(
        categoryId: categoryId,
        name: name.trim(),
        barcode: (barcode == null || barcode.trim().isEmpty) ? null : barcode.trim(),
        purchasePrice: purchasePrice,
        sellingPrice: sellingPrice,
        stock: stock,
        minimumStock: minimumStock,
        updatedAt: DateTime.now().toIso8601String(),
      );
      await _repository.update(updated);
      await loadProducts();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah produk: ${translateDbError(e)}';
      notifyListeners();
      return false;
    }
  }

  /// Hapus produk. Kalau produk ini sudah pernah terjual (ada di
  /// `transaction_items`), database akan menolak (FK `ON DELETE RESTRICT`)
  /// — pesannya diterjemahkan jadi kalimat yang jelas lewat [translateDbError].
  Future<bool> deleteProduct(int id) async {
    try {
      await _repository.delete(id);
      await loadProducts();
      return true;
    } catch (e) {
      _errorMessage = translateDbError(e);
      notifyListeners();
      return false;
    }
  }
}