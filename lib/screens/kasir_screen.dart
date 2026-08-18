import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/product_repository.dart';
import '../widgets/cart_item_row.dart';
import '../widgets/empty_state.dart';
import '../widgets/rupiah_formatter.dart';

/// Halaman Kasir (Tahap 3).
class KasirScreen extends StatefulWidget {
  const KasirScreen({super.key});

  @override
  State<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends State<KasirScreen> {
  final ProductRepository _productRepository = ProductRepository();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<Product> _products = [];
  bool _isLoadingProducts = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts({String keyword = ''}) async {
    setState(() => _isLoadingProducts = true);
    final result = keyword.trim().isEmpty
        ? await _productRepository.getAll()
        : await _productRepository.search(keyword.trim());
    if (!mounted) return;
    setState(() {
      _products = result;
      _isLoadingProducts = false;
    });
  }

  void _addToCart(Product product) {
    final cart = context.read<CartProvider>();
    final success = cart.addProduct(product);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? '${product.name} ditambahkan' : 'Stok "${product.name}" tidak mencukupi',
        ),
        duration: const Duration(milliseconds: 900),
        backgroundColor: success ? null : Colors.red,
      ),
    );
  }

  Future<void> _openCartSheet() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const _CartSheet(),
    );
    _loadProducts(keyword: _searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kasir')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari produk (nama / barcode)...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (value) {
                _debounce?.cancel();
                _debounce = Timer(
                  const Duration(milliseconds: 350),
                  () => _loadProducts(keyword: value),
                );
              },
            ),
          ),
          Expanded(
            child: _isLoadingProducts
                ? const Center(child: CircularProgressIndicator())
                : _products.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        message: 'Produk tidak ditemukan',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: _products.length,
                        itemBuilder: (context, index) {
                          final product = _products[index];
                          final habis = product.stock <= 0;
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            child: ListTile(
                              onTap: habis ? null : () => _addToCart(product),
                              title: Text(
                                product.name,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${RupiahFormatter.format(product.sellingPrice)} • Stok: ${product.stock}',
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ),
                              trailing: habis
                                  ? const Text(
                                      'Habis',
                                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 15),
                                    )
                                  : IconButton(
                                      icon: const Icon(Icons.add_circle, color: Colors.green, size: 34),
                                      onPressed: () => _addToCart(product),
                                    ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.isEmpty) return const SizedBox.shrink();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: FilledButton(
                onPressed: _openCartSheet,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  alignment: Alignment.centerLeft,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shopping_cart_outlined, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${cart.totalQuantity} item',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.normal),
                          ),
                          const Text(
                            'Lihat Keranjang',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      RupiahFormatter.format(cart.total),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Bottom sheet isi keranjang + input pembayaran + tombol Bayar.
class _CartSheet extends StatefulWidget {
  const _CartSheet();

  @override
  State<_CartSheet> createState() => _CartSheetState();
}

class _CartSheetState extends State<_CartSheet> {
  final _paymentController = TextEditingController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _paymentController.dispose();
    super.dispose();
  }

  double get _payment => double.tryParse(_paymentController.text) ?? 0;

  Future<void> _submit(CartProvider cart) async {
    if (_payment <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan jumlah pembayaran')),
      );
      return;
    }
    if (_payment < cart.total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pembayaran kurang dari total belanja')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    final txnProvider = context.read<TransactionProvider>();
    final result = await txnProvider.checkout(items: cart.items, payment: _payment);

    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(txnProvider.errorMessage ?? 'Checkout gagal')),
      );
      return;
    }

    cart.clear();
    if (!mounted) return;
    Navigator.pop(context);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('Pembayaran Berhasil', style: TextStyle(fontSize: 19)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('No. Invoice: ${result.invoiceNumber}', style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 10),
            Text('Total: ${RupiahFormatter.format(result.total)}', style: const TextStyle(fontSize: 16)),
            Text('Bayar: ${RupiahFormatter.format(result.payment)}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 6),
            Text(
              'Kembalian: ${RupiahFormatter.format(result.change)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.green),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        final change = _payment - cart.total;
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const Text('Keranjang', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const Divider(),
                if (cart.items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('Keranjang kosong', style: TextStyle(fontSize: 16))),
                  )
                else
                  ...cart.items.map(
                    (item) => CartItemRow(
                      item: item,
                      onQuantityChanged: (qty) => cart.setQuantity(item.product.id!, qty),
                      onRemove: () => cart.removeItem(item.product.id!),
                    ),
                  ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(
                      RupiahFormatter.format(cart.total),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _paymentController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Bayar',
                    prefixText: 'Rp ',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                Text(
                  'Kembalian: ${RupiahFormatter.format(change > 0 ? change : 0)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: change < 0 ? Colors.red : Colors.green.shade700,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: (cart.items.isEmpty || _isProcessing) ? null : () => _submit(cart),
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Bayar'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}