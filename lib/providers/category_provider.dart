// `hide Category` wajib di sini: package:flutter/foundation.dart punya
// class annotation bernama Category juga, yang bentrok dengan model
// Category kita sendiri di models/category.dart.
import 'package:flutter/foundation.dart' hide Category;

import '../models/category.dart';
import '../services/category_repository.dart';
import '../utils/db_error_translator.dart';

/// Provider sederhana untuk daftar kategori.
///
/// Dipakai di halaman Produk (dropdown pilih kategori) dan nanti di
/// halaman "Kelola Kategori" pada Tahap 2.
class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _repository = CategoryRepository();

  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _categories = await _repository.getAll();
    } catch (e) {
      _errorMessage = 'Gagal memuat kategori: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addCategory(String name) async {
    try {
      final category = Category(
        name: name.trim(),
        createdAt: DateTime.now().toIso8601String(),
      );
      await _repository.insert(category);
      await loadCategories();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah kategori: ${translateDbError(e)}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCategory(Category category, String newName) async {
    try {
      await _repository.update(category.copyWith(name: newName.trim()));
      await loadCategories();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah kategori: ${translateDbError(e)}';
      notifyListeners();
      return false;
    }
  }

  /// Hapus kategori. Produk yang terhubung TIDAK ikut terhapus — kolom
  /// `category_id`-nya otomatis jadi NULL (lihat FK `ON DELETE SET NULL`
  /// di `database_helper.dart`), jadi produk tetap aman.
  Future<bool> deleteCategory(int id) async {
    try {
      await _repository.delete(id);
      await loadCategories();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus kategori: ${translateDbError(e)}';
      notifyListeners();
      return false;
    }
  }
}