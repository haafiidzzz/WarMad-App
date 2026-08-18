import 'package:flutter/foundation.dart' hide Category;

import '../services/settings_repository.dart';
import '../utils/db_error_translator.dart';

/// State pengaturan toko (nama, alamat, telepon), dibaca/ditulis dari
/// tabel `settings`.
class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository = SettingsRepository();

  String storeName = 'Warung Saya';
  String storeAddress = '';
  String storePhone = '';
  bool isLoading = false;
  String? errorMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await _repository.getAll();
      storeName = (data['store_name'] ?? '').isNotEmpty ? data['store_name']! : 'Warung Saya';
      storeAddress = data['store_address'] ?? '';
      storePhone = data['store_phone'] ?? '';
    } catch (e) {
      errorMessage = translateDbError(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save({
    required String name,
    required String address,
    required String phone,
  }) async {
    try {
      await _repository.set('store_name', name);
      await _repository.set('store_address', address);
      await _repository.set('store_phone', phone);

      storeName = name.isNotEmpty ? name : 'Warung Saya';
      storeAddress = address;
      storePhone = phone;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = translateDbError(e);
      notifyListeners();
      return false;
    }
  }
}