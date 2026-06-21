import 'package:flutter/material.dart';
import '../models/transaction_model.dart';

class ReportPage extends StatelessWidget {
  final List<TransactionModel> transactions;
  const ReportPage({super.key, required this.transactions});

  // Manual month name (3 huruf)
  String _getShortMonth(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  // Format Rupiah manual (tanpa intl)
  String _formatRupiah(int amount) {
    String str = amount.toString();
    String result = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) result = '.$result';
      result = str[i] + result;
      count++;
    }
    return 'Rp $result';
  }

  // Kategori berdasarkan title
  String _getCategory(String title) {
    final t = title.toLowerCase();
    if (t.contains('makan') || t.contains('food') || t.contains('resto')) return 'Makanan';
    if (t.contains('hiburan') || t.contains('movie') || t.contains('game')) return 'Hiburan';
    if (t.contains('belanja') || t.contains('market') || t.contains('shop')) return 'Belanja';
    if (t.contains('transport') || t.contains('bensin') || t.contains('gojek')) return 'Transportasi';
    if (t.contains('pendidikan') || t.contains('buku') || t.contains('kursus')) return 'Pendidikan';
    return 'Lainnya';
  }

  // Pengeluaran per kategori (bulan ini)
  Map<String, int> get _monthlyExpenseByCategory {
    final now = DateTime.now();
    final expenses = transactions.where((t) =>
        t.type == 'keluar' &&
        t.date.month == now.month &&
        t.date.year == now.year);
    final map = <String, int>{};
    for (var e in expenses) {
      final cat = _getCategory(e.title);
      map[cat] = (map[cat] ?? 0) + e.amount;
    }
    return map;
  }

  int get _totalMonthlyExpense => _monthlyExpenseByCategory.values.fold(0, (a, b) => a + b);
  int get _totalIncome => transactions.where((t) => t.type == 'masuk').fold(0, (s, e) => s + e.amount);

  double get _averageDailyExpense {
    if (transactions.isEmpty) return 0;
    final firstDate = transactions.map((t) => t.date).reduce((a, b) => a.isBefore(b) ? a : b);
    final lastDate = transactions.map((t) => t.date).reduce((a, b) => a.isAfter(b) ? a : b);
    final days = lastDate.difference(firstDate).inDays + 1;
    final totalExpense = transactions.where((t) => t.type == 'keluar').fold(0, (s, e) => s + e.amount);
    return totalExpense / days;
  }

  MapEntry<String, int>? get _topCategory {
    final entries = _monthlyExpenseByCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return entries.isEmpty ? null : entries.first;
  }

  // Data 6 bulan terakhir
  List<_MonthlyData> get _lastSixMonthsData {
    final now = DateTime.now();
    List<_MonthlyData> result = [];
    for (int i = 5; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final monthStr = _getShortMonth(date.month);
      final income = transactions
          .where((t) => t.type == 'masuk' && t.date.year == date.year && t.date.month == date.month)
          .fold(0, (s, e) => s + e.amount);
      final expense = transactions
          .where((t) => t.type == 'keluar' && t.date.year == date.year && t.date.month == date.month)
          .fold(0, (s, e) => s + e.amount);
      result.add(_MonthlyData(monthStr, income, expense));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final top = _topCategory;
    final monthlyExpenses = _monthlyExpenseByCategory;
    final totalMonthlyExpense = _totalMonthlyExpense;
    final sixMonths = _lastSixMonthsData;
    final maxY = sixMonths.expand((e) => [e.income, e.expense]).fold(0, (max, val) => val > max ? val : max);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Laporan Keuangan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Text('Bulan ini', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),

              // Card Pengeluaran per Kategori
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pengeluaran per Kategori', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      if (monthlyExpenses.isEmpty)
                        const Center(child: Text('Tidak ada pengeluaran bulan ini'))
                      else
                        ...monthlyExpenses.entries.map((entry) {
                          final percent = (entry.value / totalMonthlyExpense * 100).toStringAsFixed(0);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${entry.key}: $percent%'),
                                Text(_formatRupiah(entry.value)),
                              ],
                            ),
                          );
                        }).toList(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Chart 6 Bulan
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Perbandingan 6 Bulan Terakhir', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 200,
                        child: Row(
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_formatRupiah(maxY)),
                                Text(_formatRupiah(maxY ~/ 2)),
                                const Text('Rp 0'),
                              ],
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: sixMonths.map((data) {
                                  double incomeHeight = maxY > 0 ? (data.income / maxY) * 150 : 0;
                                  double expenseHeight = maxY > 0 ? (data.expense / maxY) * 150 : 0;
                                  return Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      if (incomeHeight > 0)
                                        Container(width: 20, height: incomeHeight, color: Colors.green),
                                      const SizedBox(height: 4),
                                      if (expenseHeight > 0)
                                        Container(width: 20, height: expenseHeight, color: Colors.red),
                                      const SizedBox(height: 4),
                                      Text(data.month, style: const TextStyle(fontSize: 10)),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.circle, color: Colors.green, size: 12),
                          SizedBox(width: 4), Text('Pemasukan'),
                          SizedBox(width: 16),
                          Icon(Icons.circle, color: Colors.red, size: 12),
                          SizedBox(width: 4), Text('Pengeluaran'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Kelengkapan
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Kelengkapan', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      ListTile(
                        leading: const Icon(Icons.category),
                        title: const Text('Kategori Terbesar'),
                        subtitle: top != null ? Text('${top.key}: ${_formatRupiah(top.value)}') : const Text('Tidak ada data'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.monetization_on),
                        title: const Text('Total Pemasukan'),
                        subtitle: Text(_formatRupiah(_totalIncome)),
                      ),
                      ListTile(
                        leading: const Icon(Icons.calendar_today),
                        title: const Text('Rata-rata Harian'),
                        subtitle: Text(_formatRupiah(_averageDailyExpense.toInt())),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthlyData {
  final String month;
  final int income;
  final int expense;
  _MonthlyData(this.month, this.income, this.expense);
}