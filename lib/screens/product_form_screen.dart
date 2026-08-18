import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/category_provider.dart';
import '../providers/product_provider.dart';

/// Form untuk menambah produk baru atau mengedit produk yang sudah ada.
class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  bool get isEdit => product != null;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _purchasePriceController;
  late final TextEditingController _sellingPriceController;
  late final TextEditingController _stockController;
  late final TextEditingController _minimumStockController;

  int? _selectedCategoryId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;

    _nameController = TextEditingController(text: p?.name ?? '');
    _barcodeController = TextEditingController(text: p?.barcode ?? '');
    _purchasePriceController =
        TextEditingController(text: p != null ? _stripTrailingZero(p.purchasePrice) : '');
    _sellingPriceController =
        TextEditingController(text: p != null ? _stripTrailingZero(p.sellingPrice) : '');
    _stockController = TextEditingController(text: p != null ? p.stock.toString() : '0');
    _minimumStockController =
        TextEditingController(text: p != null ? p.minimumStock.toString() : '0');
    _selectedCategoryId = p?.categoryId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories();
    });
  }

  String _stripTrailingZero(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _purchasePriceController.dispose();
    _sellingPriceController.dispose();
    _stockController.dispose();
    _minimumStockController.dispose();
    super.dispose();
  }

  Future<void> _showAddCategoryDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Kategori'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nama kategori'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty && mounted) {
      final catProvider = context.read<CategoryProvider>();
      final success = await catProvider.addCategory(name);
      if (success && catProvider.categories.isNotEmpty) {
        setState(() {
          _selectedCategoryId = catProvider.categories
              .firstWhere((c) => c.name == name, orElse: () => catProvider.categories.last)
              .id;
        });
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final provider = context.read<ProductProvider>();
    final name = _nameController.text.trim();
    final barcode = _barcodeController.text.trim();
    final purchasePrice = double.parse(_purchasePriceController.text.replaceAll(',', '.'));
    final sellingPrice = double.parse(_sellingPriceController.text.replaceAll(',', '.'));
    final stock = int.parse(_stockController.text);
    final minimumStock = int.parse(_minimumStockController.text);

    bool success;
    if (widget.isEdit) {
      success = await provider.updateProduct(
        widget.product!,
        name: name,
        categoryId: _selectedCategoryId,
        barcode: barcode,
        purchasePrice: purchasePrice,
        sellingPrice: sellingPrice,
        stock: stock,
        minimumStock: minimumStock,
      );
    } else {
      success = await provider.addProduct(
        name: name,
        categoryId: _selectedCategoryId,
        barcode: barcode,
        purchasePrice: purchasePrice,
        sellingPrice: sellingPrice,
        stock: stock,
        minimumStock: minimumStock,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Gagal menyimpan produk')),
      );
    }
  }

  String? _requiredValidator(String? value, {String label = 'Field ini'}) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi';
    return null;
  }

  String? _priceValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Harga wajib diisi';
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed == null) return 'Harga harus berupa angka';
    if (parsed < 0) return 'Harga tidak boleh negatif';
    return null;
  }

  String? _intValidator(String? value, {String label = 'Field ini'}) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi';
    final parsed = int.tryParse(value);
    if (parsed == null) return '$label harus berupa angka bulat';
    if (parsed < 0) return '$label tidak boleh negatif';
    return null;
  }

  /// Peringatan non-blokir (bukan validator form) — harga jual boleh saja
  /// lebih rendah dari harga beli (misal produk promo/rugi sengaja), jadi
  /// ini cuma info, bukan error yang menghalangi simpan.
  bool _isHargaJualLebihRendah() {
    final beli = double.tryParse(_purchasePriceController.text.replaceAll(',', '.'));
    final jual = double.tryParse(_sellingPriceController.text.replaceAll(',', '.'));
    if (beli == null || jual == null) return false;
    return jual < beli;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Produk' : 'Tambah Produk'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Produk',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _requiredValidator(v, label: 'Nama produk'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _barcodeController,
              decoration: const InputDecoration(
                labelText: 'Barcode (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Consumer<CategoryProvider>(
              builder: (context, catProvider, _) {
                final categories = catProvider.categories;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: categories.any((c) => c.id == _selectedCategoryId)
                            ? _selectedCategoryId
                            : null,
                        decoration: const InputDecoration(
                          labelText: 'Kategori (opsional)',
                          border: OutlineInputBorder(),
                        ),
                        items: categories
                            .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                            .toList(),
                        onChanged: (value) => setState(() => _selectedCategoryId = value),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: _showAddCategoryDialog,
                      icon: const Icon(Icons.add),
                      tooltip: 'Tambah kategori baru',
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _purchasePriceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Harga Beli',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                    ),
                    validator: _priceValidator,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _sellingPriceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Harga Jual',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                    ),
                    validator: _priceValidator,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            if (_isHargaJualLebihRendah())
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.orange.shade700),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Harga jual lebih rendah dari harga beli. Produk ini akan terjual rugi.',
                        style: TextStyle(color: Colors.orange.shade700, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stok',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _intValidator(v, label: 'Stok'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _minimumStockController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stok Minimum',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _intValidator(v, label: 'Stok minimum'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(widget.isEdit ? 'Simpan Perubahan' : 'Simpan Produk'),
            ),
          ],
        ),
      ),
    );
  }
}