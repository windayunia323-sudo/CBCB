import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import 'add_transaction_page.dart';
import 'history_page.dart';
import 'scan_page.dart';
import '../pages/report_page.dart';
import '../pages/profile_page.dart';

class DashboardPage extends StatefulWidget {
  final String username;

  const DashboardPage({super.key, required this.username});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<TransactionModel> transactions = [];
  int currentIndex = 0;

  int get totalMasuk => transactions
      .where((e) => e.type == "masuk")
      .fold(0, (sum, item) => sum + item.amount);

  int get totalKeluar => transactions
      .where((e) => e.type == "keluar")
      .fold(0, (sum, item) => sum + item.amount);

  int get totalSaldo => totalMasuk - totalKeluar;

  void addTransaction(TransactionModel trx) {
    setState(() {
      transactions.add(trx);
    });
  }

  void deleteTransaction(int index) {
    setState(() {
      transactions.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🗑 Transaksi dihapus'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi'),
        content: const Text('Apakah Anda yakin ingin menghapus transaksi ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              deleteTransaction(index);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _openScan() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ScanPage()),
    );
    if (result != null && result is TransactionModel) {
      addTransaction(result);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Transaksi dari scan berhasil ditambahkan!'),
          backgroundColor: Colors.teal,
        ),
      );
    }
  }

  Widget buildHome() {
    String name = widget.username.split('@')[0];
    // Karena sudah ada AppBar, kita tidak perlu SafeArea lagi agar tidak double padding
    return Column(
      children: [
        // HEADER (tanpa SafeArea)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Colors.teal, Colors.blue]),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(40),
              bottomRight: Radius.circular(40),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Halo, $name!",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        "Siap mengatur keuanganmu!",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: _openScan,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.qr_code_scanner,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.blue.shade200,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Rp $totalSaldo",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Pemasukan"),
                      Text(
                        "Rp $totalMasuk",
                        style: const TextStyle(color: Colors.green),
                      ),
                    ],
                  ),
                  Container(width: 1, height: 30, color: Colors.black),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text("Pengeluaran"),
                      Text(
                        "Rp $totalKeluar",
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Expanded(
          child: transactions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long,
                          size: 60, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Text(
                        "Belum ada transaksi",
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: _openScan,
                        icon: const Icon(Icons.qr_code_scanner),
                        label: const Text("Scan Struk"),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final trx = transactions[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade200,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.monetization_on),
                          const SizedBox(width: 10),
                          Expanded(child: Text(trx.title)),
                          Text(
                            "${trx.type == "keluar" ? "-" : "+"}Rp ${trx.amount}",
                            style: TextStyle(
                              color: trx.type == "keluar"
                                  ? Colors.red
                                  : Colors.green,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => confirmDelete(index),
                            tooltip: 'Hapus transaksi',
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildHome(),
      HistoryPage(transactions: transactions),
      ReportPage(transactions: transactions),
      ProfilePage(username: widget.username),
    ];

    return Scaffold(
      // AppBar agar ikon drawer terlihat (☰)
      appBar: AppBar(
        title: const Text('Aplikasi Keuangan'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0, // hilangkan bayangan agar menyatu dengan header
      ),
      // Navigation Drawer (menu samping)
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.teal, Colors.blue]),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Menu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Navigasi Cepat',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Colors.teal),
              title: const Text('Beranda'),
              tileColor: currentIndex == 0 ? Colors.teal.shade50 : null,
              onTap: () {
                setState(() => currentIndex = 0);
                Navigator.pop(context); // tutup drawer
              },
            ),
            ListTile(
              leading: const Icon(Icons.history, color: Colors.teal),
              title: const Text('Riwayat'),
              tileColor: currentIndex == 1 ? Colors.teal.shade50 : null,
              onTap: () {
                setState(() => currentIndex = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart, color: Colors.teal),
              title: const Text('Laporan'),
              tileColor: currentIndex == 2 ? Colors.teal.shade50 : null,
              onTap: () {
                setState(() => currentIndex = 2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person, color: Colors.teal),
              title: const Text('Profil'),
              tileColor: currentIndex == 3 ? Colors.teal.shade50 : null,
              onTap: () {
                setState(() => currentIndex = 3);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                // Kembali ke halaman login (pastikan rute '/login' sudah terdaftar)
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
      body: pages[currentIndex],
      floatingActionButton: currentIndex == 0
          ? Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FloatingActionButton.small(
                  heroTag: 'scan',
                  backgroundColor: Colors.teal,
                  onPressed: _openScan,
                  child: const Icon(Icons.qr_code_scanner, color: Colors.white),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  heroTag: 'add',
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddTransactionPage()),
                    );
                    if (result != null && result is TransactionModel) {
                      addTransaction(result);
                    }
                  },
                  child: const Icon(Icons.add),
                ),
              ],
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.history), label: "Riwayat"),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: "Laporan"),
          BottomNavigationBarItem(
              icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}