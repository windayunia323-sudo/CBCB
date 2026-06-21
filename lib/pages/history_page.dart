import 'package:flutter/material.dart';
import '../models/transaction_model.dart';

class HistoryPage extends StatefulWidget {
  final List<TransactionModel> transactions;

  const HistoryPage({super.key, required this.transactions});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String searchQuery = '';
  String filterType = 'Semua';
  String filterMonth = 'Semua';

  List<String> get availableMonths {
    final months = widget.transactions
        .map((e) => _formatMonth(e.date))
        .toSet()
        .toList();
    months.sort();
    return ['Semua', ...months.reversed.toList()];
  }

  String _formatMonth(DateTime date) {
    const names = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return '${names[date.month]} ${date.year}';
  }

  String _formatDate(DateTime date) {
    const names = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return '${date.day} ${names[date.month]} ${date.year}';
  }

  List<TransactionModel> get filteredTransactions {
    return widget.transactions.where((trx) {
      final matchSearch =
          trx.title.toLowerCase().contains(searchQuery.toLowerCase());
      final matchType =
          filterType == 'Semua' || trx.type == filterType.toLowerCase();
      final matchMonth =
          filterMonth == 'Semua' || _formatMonth(trx.date) == filterMonth;
      return matchSearch && matchType && matchMonth;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  int get totalMasuk => filteredTransactions
      .where((e) => e.type == 'masuk')
      .fold(0, (sum, e) => sum + e.amount);

  int get totalKeluar => filteredTransactions
      .where((e) => e.type == 'keluar')
      .fold(0, (sum, e) => sum + e.amount);

  String _formatRupiah(int amount) {
    final str = amount.toString();
    final result = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) result.write('.');
      result.write(str[i]);
      count++;
    }
    return result.toString().split('').reversed.join();
  }

  IconData _getIcon(String title) {
    final t = title.toLowerCase();
    if (t.contains('makan') || t.contains('food') || t.contains('resto')) {
      return Icons.restaurant;
    } else if (t.contains('belanja') ||
        t.contains('alfamart') ||
        t.contains('indomaret') ||
        t.contains('market')) {
      return Icons.shopping_cart;
    } else if (t.contains('gaji') || t.contains('salary')) {
      return Icons.monetization_on;
    } else if (t.contains('bensin') ||
        t.contains('motor') ||
        t.contains('mobil') ||
        t.contains('transport')) {
      return Icons.two_wheeler;
    } else if (t.contains('freelance') ||
        t.contains('project') ||
        t.contains('kerja')) {
      return Icons.work;
    } else {
      return Icons.receipt_long;
    }
  }

  Color _getIconBgColor(String type) {
    return type == 'masuk' ? Colors.green.shade100 : Colors.orange.shade100;
  }

  Color _getIconColor(String type) {
    return type == 'masuk' ? Colors.green.shade700 : Colors.orange.shade700;
  }

  // ========== TAMBAHAN: Bottom Sheet ==========
  void _showTransactionDetail(TransactionModel trx) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              trx.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Jumlah   : Rp ${_formatRupiah(trx.amount)}'),
            const SizedBox(height: 6),
            Text('Tipe       : ${trx.type == 'masuk' ? 'Pemasukan' : 'Pengeluaran'}'),
            const SizedBox(height: 6),
            Text('Tanggal : ${_formatDate(trx.date)}'),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  // ========== AKHIR TAMBAHAN ==========

  @override
  Widget build(BuildContext context) {
    final data = filteredTransactions;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER (tidak berubah)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.teal, Colors.blue],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Riwayat Transaksi',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => searchQuery = v),
                      decoration: const InputDecoration(
                        hintText: 'Search now...',
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                        prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.trending_up,
                                    color: Colors.white, size: 18),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Pemasukan',
                                      style: TextStyle(color: Colors.white70, fontSize: 11)),
                                  Text(
                                    'Rp ${_formatRupiah(totalMasuk)}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(width: 1, height: 30, color: Colors.white38),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text('Pengeluaran',
                                      style: TextStyle(color: Colors.white70, fontSize: 11)),
                                  Text(
                                    'Rp ${_formatRupiah(totalKeluar)}',
                                    style: const TextStyle(
                                        color: Colors.redAccent,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.trending_down,
                                    color: Colors.redAccent, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _DropdownFilter(
                      value: filterType,
                      items: const ['Semua', 'Masuk', 'Keluar'],
                      onChanged: (v) => setState(() => filterType = v!),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DropdownFilter(
                      value: availableMonths.contains(filterMonth) ? filterMonth : 'Semua',
                      items: availableMonths,
                      onChanged: (v) => setState(() => filterMonth = v!),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: data.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long, size: 60, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('Tidak ada transaksi', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final trx = data[index];
                        final isKeluar = trx.type == 'keluar';

                        // ========== TAMBAHAN: Bungkus dengan InkWell ==========
                        return InkWell(
                          onTap: () => _showTransactionDetail(trx),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.blue.shade100, width: 1),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: _getIconBgColor(trx.type),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _getIcon(trx.title),
                                    color: _getIconColor(trx.type),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        trx.title,
                                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        _formatDate(trx.date),
                                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${isKeluar ? '-' : '+'}Rp ${_formatRupiah(trx.amount)}',
                                      style: TextStyle(
                                        color: isKeluar ? Colors.red : Colors.green,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isKeluar ? Colors.red.shade50 : Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isKeluar ? 'Keluar' : 'Masuk',
                                        style: TextStyle(
                                          color: isKeluar ? Colors.red : Colors.green,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                        // ========== AKHIR TAMBAHAN ==========
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownFilter extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropdownFilter({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          style: const TextStyle(
              color: Colors.black87,
              fontSize: 13,
              fontWeight: FontWeight.w500),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}