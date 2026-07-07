import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';

class PaymentInstructionScreen extends StatefulWidget {
  final String method;
  final int amount;
  const PaymentInstructionScreen({super.key, this.method = "BCA Virtual Account", this.amount = 175000});

  @override
  State<PaymentInstructionScreen> createState() => _PaymentInstructionScreenState();
}

class _PaymentInstructionScreenState extends State<PaymentInstructionScreen> {
  late Timer _timer;
  Duration _remaining = const Duration(hours: 24);
  final String _vaNumber = "8801 7722 3344 5566";

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining.inSeconds > 0) {
        setState(() => _remaining -= const Duration(seconds: 1));
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatPrice(int p) => p.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Instruksi Pembayaran", style: TextStyle(color: Color(0xFF2C3E50), fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white, elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF2C3E50)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Timer countdown
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF2C3E50), Color(0xFF34495E)]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(children: [
              const Text("Selesaikan pembayaran dalam", style: TextStyle(color: Colors.white60, fontSize: 12)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _timerBox(_remaining.inHours.toString().padLeft(2, '0')),
                const Text(" : ", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
                _timerBox((_remaining.inMinutes % 60).toString().padLeft(2, '0')),
                const Text(" : ", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
                _timerBox((_remaining.inSeconds % 60).toString().padLeft(2, '0')),
              ]),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const SizedBox(width: 64), const Text("Jam", style: TextStyle(color: Colors.white38, fontSize: 10)),
                const SizedBox(width: 40), const Text("Menit", style: TextStyle(color: Colors.white38, fontSize: 10)),
                const SizedBox(width: 36), const Text("Detik", style: TextStyle(color: Colors.white38, fontSize: 10)),
              ]),
            ]),
          ),
          const SizedBox(height: 14),

          // Total
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text("Total Pembayaran", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              Text("Rp ${_formatPrice(widget.amount)}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFFE74C3C))),
            ]),
          ),
          const SizedBox(height: 14),

          // VA Number
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: const Color(0xFF2C3E50).withValues(alpha: 0.06), borderRadius: BorderRadius.circular(6)),
                  child: const Text("BCA", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF2C3E50))),
                ),
                const SizedBox(width: 10),
                Text(widget.method, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
              ]),
              const SizedBox(height: 14),
              const Text("Nomor Virtual Account", style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(child: Text(_vaNumber, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF2C3E50), letterSpacing: 1.5))),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _vaNumber.replaceAll(' ', '')));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Nomor VA berhasil disalin!"), backgroundColor: Color(0xFF27AE60), duration: Duration(seconds: 2)));
                  },
                  icon: const Icon(Icons.copy, size: 14),
                  label: const Text("Salin", style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF2C3E50), side: BorderSide(color: Colors.grey.shade300), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 14),

          // Steps
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("Cara Pembayaran", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
              const SizedBox(height: 12),
              _step(1, "Buka aplikasi BCA Mobile atau ATM BCA."),
              _step(2, "Pilih menu Transfer > ke BCA Virtual Account."),
              _step(3, "Masukkan nomor VA di atas."),
              _step(4, "Periksa detail pembayaran, pastikan nominal sesuai."),
              _step(5, "Konfirmasi dan selesaikan pembayaran."),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _timerBox(String value) {
    return Container(
      width: 56, padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
      child: Text(value, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
    );
  }

  Widget _step(int n, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 24, height: 24,
          decoration: BoxDecoration(color: const Color(0xFF2C3E50).withValues(alpha: 0.08), shape: BoxShape.circle),
          child: Center(child: Text("$n", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50)))),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: TextStyle(fontSize: 13, color: Colors.grey.shade600))),
      ]),
    );
  }
}
