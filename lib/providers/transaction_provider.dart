import 'package:flutter/foundation.dart' hide Category;

import '../models/cart_item.dart';
import '../models/transaction_model.dart';
import '../services/transaction_repository.dart';
import '../utils/db_error_translator.dart';

/// Provider yang membungkus [TransactionRepository.checkout].
class TransactionProvider extends ChangeNotifier {
  final TransactionRepository _repository = TransactionRepository();

  bool _isProcessing = false;
  String? _errorMessage;

  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;

  /// Melakukan checkout. Mengembalikan [TransactionModel] kalau berhasil,
  /// atau `null` kalau gagal (pesan errornya ada di [errorMessage]).
  Future<TransactionModel?> checkout({
    required List<CartItem> items,
    required double payment,
  }) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.checkout(items: items, payment: payment);
      _isProcessing = false;
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = translateDbError(e);
      _isProcessing = false;
      notifyListeners();
      return null;
    }
  }
}