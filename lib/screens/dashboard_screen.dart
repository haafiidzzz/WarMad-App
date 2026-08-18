import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/settings_provider.dart';
import '../services/product_repository.dart';
import '../services/report_repository.dart';
import '../widgets/rupiah_formatter.dart';
import 'category_list_screen.dart';
import 'history_screen.dart';
import 'kasir_screen.dart';
import 'product_list_screen.dart';
import 'report_screen.dart';
import 'settings_screen.dart';

const _namaHari = ['Senin', 'Selasa', 'Rabu', 'Kamis', "Jum'at", 'Sabtu', 'Minggu'];
const _namaBulan = [
  '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// Halaman Dashboard (Tahap 4) — jadi halaman utama (home) aplikasi.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ProductRepository _productRepository = ProductRepository();
  final ReportRepository _reportRepository = ReportRepository();

  bool _isLoading = true;
  int _totalTransaksiHariIni = 0;
  double _omzetHariIni = 0;
  int _jumlahProduk = 0;
  List<Product> _stokMenipis = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsProvider>().load();
    });
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);
    final today = DateTime.now();

    final totalTransaksi = await _reportRepository.transactionCountOnDate(today);
    final omzet = await _reportRepository.omzetOnDate(today);
    final jumlahProduk = await _productRepository.count();
    final stokMenipis = await _productRepository.getStokMenipis();

    if (!mounted) return;
    setState(() {
      _totalTransaksiHariIni = totalTransaksi;
      _omzetHariIni = omzet;
      _jumlahProduk = jumlahProduk;
      _stokMenipis = stokMenipis;
      _isLoading = false;
    });
  }

  Future<void> _navigateAndRefresh(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _loadDashboard();
  }

  String get _tanggalHariIni {
    final now = DateTime.now();
    final hari = _namaHari[now.weekday - 1];
    return '$hari, ${now.day} ${_namaBulan[now.month]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<SettingsProvider>(
          builder: (context, settings, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(settings.storeName),
              Text(
                _tanggalHariIni,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.normal,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Pengaturan',
            onPressed: () => _navigateAndRefresh(const SettingsScreen()),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboard,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Transaksi Hari Ini',
                          value: '$_totalTransaksiHariIni',
                          icon: Icons.receipt_long_outlined,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: 'Omzet Hari Ini',
                          value: RupiahFormatter.format(_omzetHariIni),
                          icon: Icons.payments_outlined,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Jumlah Produk',
                          value: '$_jumlahProduk',
                          icon: Icons.inventory_2_outlined,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: 'Stok Menipis',
                          value: '${_stokMenipis.length}',
                          icon: Icons.warning_amber_outlined,
                          color: _stokMenipis.isEmpty ? Colors.grey : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  if (_stokMenipis.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('Produk Stok Menipis', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: _stokMenipis.take(5).map((product) {
                          return ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.warning_amber_outlined, color: Colors.red, size: 22),
                            ),
                            title: Text(product.name),
                            trailing: Text(
                              'Sisa ${product.stock}',
                              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  const Text('Menu', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.95,
                    children: [
                      _MenuTile(
                        icon: Icons.point_of_sale_outlined,
                        label: 'Kasir',
                        color: Colors.green,
                        onTap: () => _navigateAndRefresh(const KasirScreen()),
                      ),
                      _MenuTile(
                        icon: Icons.inventory_2_outlined,
                        label: 'Produk',
                        color: Colors.orange,
                        onTap: () => _navigateAndRefresh(const ProductListScreen()),
                      ),
                      _MenuTile(
                        icon: Icons.warehouse_outlined,
                        label: 'Stok',
                        color: Colors.brown,
                        onTap: () => _navigateAndRefresh(const ProductListScreen()),
                      ),
                      _MenuTile(
                        icon: Icons.history_outlined,
                        label: 'Riwayat',
                        color: Colors.blue,
                        onTap: () => _navigateAndRefresh(const HistoryScreen()),
                      ),
                      _MenuTile(
                        icon: Icons.bar_chart_outlined,
                        label: 'Laporan',
                        color: Colors.purple,
                        onTap: () => _navigateAndRefresh(const ReportScreen()),
                      ),
                      _MenuTile(
                        icon: Icons.category_outlined,
                        label: 'Kategori',
                        color: Colors.teal,
                        onTap: () => _navigateAndRefresh(const CategoryListScreen()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 26, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}