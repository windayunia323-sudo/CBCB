import 'package:flutter/material.dart';
import '../models/transaction_model.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage>
    with SingleTickerProviderStateMixin {
  bool isTorchOn = false;
  late AnimationController _scanController;
  late Animation<double> _scanAnimation;

  @override
  void initState() {
    super.initState();
    // Animasi garis scan naik-turun
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scanAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _scanController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  // Simulasi hasil scan → muncul dialog input transaksi
  void _onScanResult(BuildContext context) {
    _scanController.stop();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _ScanResultSheet(
        onSave: (trx) {
          Navigator.pop(ctx);
          Navigator.pop(context, trx); // kirim balik ke dashboard
        },
        onCancel: () {
          Navigator.pop(ctx);
          _scanController.repeat(reverse: true);
        },
      ),
    );
  }

  // Simulasi pilih dari galeri
  void _pickFromGallery() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur galeri segera hadir')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── HEADER ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: Colors.black),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Scan Struk',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── AREA SCAN ──
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Kotak scan dengan gradient + corner brackets
                    GestureDetector(
                      onTap: () => _onScanResult(context),
                      child: Container(
                        width: double.infinity,
                        height: 280,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF2ECC9A),
                              Color(0xFF1A8FC1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Stack(
                          children: [
                            // Icon QR di tengah
                            Center(
                              child: Icon(
                                Icons.qr_code_scanner,
                                size: 100,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),

                            // Garis scan animasi
                            AnimatedBuilder(
                              animation: _scanAnimation,
                              builder: (context, child) {
                                return Positioned(
                                  top: 40 + (_scanAnimation.value * 160),
                                  left: 20,
                                  right: 20,
                                  child: Container(
                                    height: 2,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.white
                                              .withValues(alpha: 0.8),
                                          blurRadius: 8,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                            // Corner brackets — kiri atas
                            Positioned(
                              top: 12,
                              left: 12,
                              child: _CornerBracket(position: CornerPosition.topLeft),
                            ),
                            // Corner brackets — kanan atas
                            Positioned(
                              top: 12,
                              right: 12,
                              child: _CornerBracket(position: CornerPosition.topRight),
                            ),
                            // Corner brackets — kiri bawah
                            Positioned(
                              bottom: 40,
                              left: 12,
                              child: _CornerBracket(position: CornerPosition.bottomLeft),
                            ),
                            // Corner brackets — kanan bawah
                            Positioned(
                              bottom: 40,
                              right: 12,
                              child: _CornerBracket(position: CornerPosition.bottomRight),
                            ),

                            // Label bawah
                            const Positioned(
                              bottom: 14,
                              left: 0,
                              right: 0,
                              child: Text(
                                'Scan Kode Struk',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'Arahkan kamera ke QR/barcode struk\natau ketuk area scan untuk demo',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── BOTTOM TOOLBAR ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Senter
                  _ToolButton(
                    icon: isTorchOn ? Icons.flashlight_on : Icons.flashlight_off,
                    label: 'Senter',
                    isActive: isTorchOn,
                    onTap: () {
                      setState(() => isTorchOn = !isTorchOn);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isTorchOn ? 'Senter menyala' : 'Senter mati'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),

                  // Scan QR (aktif / tengah)
                  _ToolButton(
                    icon: Icons.qr_code_2,
                    label: 'Scan QR',
                    isActive: true,
                    onTap: () => _onScanResult(context),
                  ),

                  // Galeri
                  _ToolButton(
                    icon: Icons.photo_library_outlined,
                    label: 'Galeri',
                    isActive: false,
                    onTap: _pickFromGallery,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── CORNER BRACKET WIDGET ──
enum CornerPosition { topLeft, topRight, bottomLeft, bottomRight }

class _CornerBracket extends StatelessWidget {
  final CornerPosition position;
  const _CornerBracket({required this.position});

  @override
  Widget build(BuildContext context) {
    const double size = 24;
    const double thickness = 3;
    const color = Color(0xFF2255CC);

    bool showTop =
        position == CornerPosition.topLeft || position == CornerPosition.topRight;
    bool showLeft =
        position == CornerPosition.topLeft || position == CornerPosition.bottomLeft;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Horizontal bar
          Positioned(
            top: showTop ? 0 : null,
            bottom: showTop ? null : 0,
            left: showLeft ? 0 : null,
            right: showLeft ? null : 0,
            child: Container(
              width: size,
              height: thickness,
              color: color,
            ),
          ),
          // Vertical bar
          Positioned(
            top: showTop ? 0 : null,
            bottom: showTop ? null : 0,
            left: showLeft ? 0 : null,
            right: showLeft ? null : 0,
            child: Container(
              width: thickness,
              height: size,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ── TOOL BUTTON ──
class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ToolButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: isActive
                  ? const Color(0xFF1A8FC1).withValues(alpha: 0.12)
                  : Colors.grey.shade100,
              shape: BoxShape.circle,
              border: isActive
                  ? Border.all(color: const Color(0xFF1A8FC1), width: 1.5)
                  : null,
            ),
            child: Icon(
              icon,
              color: isActive ? const Color(0xFF1A8FC1) : Colors.grey.shade600,
              size: 26,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isActive ? const Color(0xFF1A8FC1) : Colors.grey.shade600,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

// ── BOTTOM SHEET HASIL SCAN ──
class _ScanResultSheet extends StatefulWidget {
  final Function(TransactionModel) onSave;
  final VoidCallback onCancel;

  const _ScanResultSheet({required this.onSave, required this.onCancel});

  @override
  State<_ScanResultSheet> createState() => _ScanResultSheetState();
}

class _ScanResultSheetState extends State<_ScanResultSheet> {
  final titleController = TextEditingController(text: 'Belanja Struk');
  final amountController = TextEditingController();
  String type = 'keluar';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.qr_code_scanner, color: Colors.teal),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Struk Terdeteksi!',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    'Lengkapi detail transaksi',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Deskripsi
          TextField(
            controller: titleController,
            decoration: InputDecoration(
              labelText: 'Deskripsi',
              prefixIcon: const Icon(Icons.receipt_long),
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Nominal
          TextField(
            controller: amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Nominal (Rp)',
              prefixIcon: const Icon(Icons.monetization_on),
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Tipe
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: type,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'masuk', child: Text('Pemasukan')),
                  DropdownMenuItem(value: 'keluar', child: Text('Pengeluaran')),
                ],
                onChanged: (val) => setState(() => type = val!),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Tombol
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onCancel,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {
                    final title = titleController.text;
                    final amount = int.tryParse(amountController.text) ?? 0;
                    if (title.isEmpty || amount == 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lengkapi deskripsi dan nominal'),
                        ),
                      );
                      return;
                    }
                    widget.onSave(
                      TransactionModel(
                        title: title,
                        amount: amount,
                        type: type,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Simpan Transaksi',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}