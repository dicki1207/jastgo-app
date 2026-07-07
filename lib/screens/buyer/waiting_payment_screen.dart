import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import '../common/main_navigation.dart';
import 'payment_success_screen.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';

class WaitingPaymentScreen extends StatefulWidget {
  final String snapToken;
  final String invoiceNumber;
  final int totalAmount;
  final String paymentMethod;
  final String? vaNumber;
  final String? qrUrl;
  final String? deeplink;
  final DateTime? expiryTime;

  const WaitingPaymentScreen({
    super.key,
    required this.snapToken,
    required this.invoiceNumber,
    required this.totalAmount,
    required this.paymentMethod,
    this.vaNumber,
    this.qrUrl,
    this.deeplink,
    this.expiryTime,
  });

  @override
  State<WaitingPaymentScreen> createState() => _WaitingPaymentScreenState();
}

class _WaitingPaymentScreenState extends State<WaitingPaymentScreen> {
  Timer? _countdownTimer;
  Duration _timeLeft = const Duration(hours: 24);

  @override
  void initState() {
    super.initState();
    if (widget.expiryTime != null) {
      final diff = widget.expiryTime!.difference(DateTime.now());
      _timeLeft = diff.isNegative ? Duration.zero : diff;
    }
    _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft.inSeconds > 0) {
        if (mounted) {
          setState(() {
            _timeLeft = _timeLeft - const Duration(seconds: 1);
          });
        }
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _openDeeplink() async {
    if (widget.deeplink == null) return;
    final uri = Uri.parse(widget.deeplink!);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Tidak dapat membuka aplikasi: $e")));
      }
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Nomor disalin ke clipboard!"), backgroundColor: Colors.green),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Selesaikan Pembayaran", style: TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            const Icon(Icons.access_time_filled, size: 60, color: Colors.orange),
            const SizedBox(height: 16),
            const Text("Menunggu Pembayaran", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 8),
            Text("No. Invoice: ${widget.invoiceNumber}", style: const TextStyle(fontSize: 14, color: Colors.grey)),
            
            const SizedBox(height: 24),

            // Timer
            if (_timeLeft.inSeconds > 0)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange.shade200)),
                child: Column(
                  children: [
                    const Text("Sisa Waktu Pembayaran", style: TextStyle(fontSize: 13, color: Colors.orange)),
                    const SizedBox(height: 4),
                    Text(
                      "${_timeLeft.inHours.toString().padLeft(2, '0')} : ${(_timeLeft.inMinutes % 60).toString().padLeft(2, '0')} : ${(_timeLeft.inSeconds % 60).toString().padLeft(2, '0')}",
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.deepOrange, letterSpacing: 2),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.timer_off, color: Colors.red, size: 24),
                    SizedBox(width: 10),
                    Text("Waktu pembayaran habis.", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Native Payment UI
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(widget.paymentMethod, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 20),
                  
                  if (widget.vaNumber != null) ...[
                    const Text("Nomor Virtual Account", style: TextStyle(fontSize: 13, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              widget.vaNumber!, 
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                              overflow: TextOverflow.visible,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => _copyToClipboard(widget.vaNumber!),
                            child: const Text("SALIN", style: TextStyle(color: Color(0xFF2980B9), fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                    ),
                  ] else if (widget.qrUrl != null) ...[
                    const Text("Scan QRIS Berikut", style: TextStyle(fontSize: 13, color: Colors.grey)),
                    const SizedBox(height: 12),
                    CachedNetworkImage(imageUrl: 
                      widget.qrUrl!,
                      height: 200,
                      width: 200,
                      fit: BoxFit.contain,
                      httpHeaders: const {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'},
                      errorWidget: (context, url, error) {
                        return Column(
                          children: [
                            const Icon(Icons.qr_code_2, size: 100, color: Colors.grey),
                            const SizedBox(height: 8),
                            const Text(
                              "Gagal memuat QR dari Midtrans Sandbox\n(Gunakan tombol simulasi di bawah)", 
                              textAlign: TextAlign.center, 
                              style: TextStyle(color: Colors.red, fontSize: 12)
                            ),
                          ],
                        );
                      },
                    ),
                  ] else if (widget.deeplink != null) ...[
                    ElevatedButton.icon(
                      onPressed: _openDeeplink,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text("Buka Aplikasi E-Wallet"),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00AED6), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24)),
                    ),
                  ] else ...[
                    const Text("Silakan selesaikan pembayaran Anda.", style: TextStyle(color: Colors.grey)),
                  ],

                  const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Divider(height: 1)),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Tagihan", style: TextStyle(fontSize: 14, color: Colors.black54)),
                      Text("Rp ${_formatPrice(widget.totalAmount)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF2980B9))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, -5))]),
        child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        final token = await DbHelper.getToken();
                        if (token == null) return;
                        final res = await ApiService.simulatePayment(token: token, invoiceNumber: widget.invoiceNumber);
                        if (res['success'] == true) {
                          if (!context.mounted) return;
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const PaymentSuccessScreen()));
                        } else {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'])));
                        }
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e")));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                    ),
                    child: const Text("Simulasi Pembayaran (Dev)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const MainNavigation(initialIndex: 1)),
                        (route) => false,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      foregroundColor: Colors.black87,
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                    ),
                    child: const Text("Kembali ke Daftar Pesanan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
        ),
      ),
    );
  }
}
