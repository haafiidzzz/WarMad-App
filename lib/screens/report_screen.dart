import 'package:flutter/material.dart';

import '../models/produk_terlaris.dart';
import '../services/report_repository.dart';
import '../widgets/empty_state.dart';
import '../widgets/rupiah_formatter.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final ReportRepository _repository = ReportRepository();
  DateTime _selectedDate = DateTime.now();

  bool _isLoading = true;
  double _omzet = 0;
  int _jumlahTransaksi = 0;
  int _totalBarangTerjual = 0;
  List<ProdukTerlaris> _produkTerlaris = [];

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _isLoading = true);

    final omzet = await _repository.omzetOnDate(_selectedDate);
    final jumlahTransaksi = await _repository.transactionCountOnDate(_selectedDate);
    final totalBarang = await _repository.totalBarangTerjualOnDate(_selectedDate);
    final produkTerlaris = await _repository.produkTerlarisOnDate(_selectedDate);

    if (!mounted) return;
    setState(() {
      _omzet = omzet;
      _jumlahTransaksi = jumlahTransaksi;
      _totalBarangTerjual = totalBarang;
      _produkTerlaris = produkTerlaris;
      _isLoading = false;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _loadReport();
    }
  }

  String _formatDate(DateTime date) {
    final two = (int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReport,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: Text(_formatDate(_selectedDate)),
                      trailing: const Icon(Icons.edit_calendar_outlined),
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Omzet',
                          value: RupiahFormatter.format(_omzet),
                          icon: Icons.payments_outlined,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: 'Transaksi',
                          value: '$_jumlahTransaksi',
                          icon: Icons.receipt_long_outlined,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    label: 'Total Barang Terjual',
                    value: '$_totalBarangTerjual pcs',
                    icon: Icons.inventory_2_outlined,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 20),
                  const Text('Produk Terlaris', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_produkTerlaris.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: EmptyState(
                        icon: Icons.bar_chart_outlined,
                        message: 'Belum ada penjualan di tanggal ini',
                      ),
                    )
                  else
                    Card(
                      child: Column(
                        children: _produkTerlaris.asMap().entries.map((entry) {
                          final index = entry.key;
                          final produk = entry.value;
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: index == 0
                                  ? Colors.amber
                                  : Theme.of(context).colorScheme.surfaceContainerHighest,
                              foregroundColor: index == 0 ? Colors.white : null,
                              child: Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            title: Text(produk.productName, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${produk.totalQuantity} pcs terjual'),
                            trailing: Text(
                              RupiahFormatter.format(produk.totalOmzet),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          );
                        }).toList(),
                      ),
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
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}