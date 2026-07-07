import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'waiting_payment_screen.dart';
import '../../services/api_service.dart';

import '../../services/db_helper.dart';

class PaymentSelectionScreen extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final String alamatPengiriman;
  final int totalAmount;
  final int baseAmount;
  final String? catatan;

  const PaymentSelectionScreen({
    super.key,
    required this.items,
    required this.alamatPengiriman,
    required this.totalAmount,
    required this.baseAmount,
    this.catatan,
  });

  @override
  State<PaymentSelectionScreen> createState() => _PaymentSelectionScreenState();
}

class _PaymentSelectionScreenState extends State<PaymentSelectionScreen> {
  String? _selectedMethod;
  int get _adminFee => widget.totalAmount - widget.baseAmount;
  bool _isLoading = false;

  Future<void> _buatPesanan() async {
    if (_selectedMethod == null) return;
    
    setState(() => _isLoading = true);
    try {
      final token = await DbHelper.getToken();
      if (token == null) {
        throw Exception("Sesi telah habis, silakan login kembali.");
      }

      final res = await ApiService.checkout(
        token: token,
        items: widget.items,
        alamatPengiriman: widget.alamatPengiriman,
        paymentMethod: _selectedMethod!,
        catatan: widget.catatan,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (res['success'] == true) {
        String snapToken = res['data']['snap_token'] ?? '';
        String invoice = res['data']['invoice_number'] ?? '';
        String? vaNumber = res['data']['va_number'];
        String? qrUrl = res['data']['qr_url'];
        String? deeplink = res['data']['deeplink'];

        // Hapus barang dari keranjang jika ada cart_id
        for (var item in widget.items) {
          if (item.containsKey('cart_id') && item['cart_id'] != null) {
            await DbHelper.removeFromCart(item['cart_id'] as int);
          }
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => WaitingPaymentScreen(
              snapToken: snapToken,
              invoiceNumber: invoice,
              totalAmount: widget.totalAmount,
              paymentMethod: _selectedMethod!,
              vaNumber: vaNumber,
              qrUrl: qrUrl,
              deeplink: deeplink,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Gagal membuat pesanan'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Pilih Pembayaran", style: TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1A1A2E), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF2980B9)))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white, 
                    borderRadius: BorderRadius.circular(16), 
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))
                    ]
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Ringkasan Pembayaran", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 16),
                      _summaryRow("Harga Barang / DP", "Rp ${widget.baseAmount}"),
                      const SizedBox(height: 10),
                      _summaryRow("Biaya Admin Aplikasi", "Rp $_adminFee"),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(height: 1),
                      ),
                      _summaryRow("Total Tagihan", "Rp ${widget.totalAmount}", isBold: true, color: const Color(0xFF2980B9), fontSize: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                const Text("QRIS & E-Wallet", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                const SizedBox(height: 12),
                _paymentOption("QRIS", _getBankIconUrl("QRIS"), Icons.qr_code, isQris: true),
                _paymentOption("GoPay", _getBankIconUrl("GoPay"), Icons.account_balance_wallet),
                _paymentOption("OVO", _getBankIconUrl("OVO"), Icons.account_balance_wallet),
                _paymentOption("DANA", _getBankIconUrl("DANA"), Icons.account_balance_wallet),
                _paymentOption("ShopeePay", _getBankIconUrl("ShopeePay"), Icons.account_balance_wallet),
                
                const SizedBox(height: 24),
                
                const Text("Transfer Bank (Virtual Account)", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                const SizedBox(height: 12),
                _paymentOption("BCA Virtual Account", _getBankIconUrl("BCA"), Icons.account_balance),
                _paymentOption("Mandiri Virtual Account", _getBankIconUrl("Mandiri"), Icons.account_balance),
                _paymentOption("BNI Virtual Account", _getBankIconUrl("BNI"), Icons.account_balance),
                _paymentOption("BRI Virtual Account", _getBankIconUrl("BRI"), Icons.account_balance),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white, 
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, -5))]
        ),
        child: SafeArea(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: (_selectedMethod != null && !_isLoading)
                  ? const LinearGradient(colors: [Color(0xFF1B2838), Color(0xFF2980B9)])
                  : null,
              color: (_selectedMethod == null || _isLoading) ? Colors.grey.shade300 : null,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ElevatedButton(
              onPressed: (_selectedMethod == null || _isLoading) ? null : _buatPesanan,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.transparent, 
                foregroundColor: Colors.white, 
                shadowColor: Colors.transparent,
                disabledBackgroundColor: Colors.transparent, 
                disabledForegroundColor: Colors.grey.shade600,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
              ),
              child: const Text("Buat Pesanan Sekarang", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false, Color color = Colors.black54, double fontSize = 14}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: fontSize, color: Colors.black87, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(fontSize: fontSize, fontWeight: isBold ? FontWeight.w900 : FontWeight.w600, color: color)),
      ],
    );
  }

  String _getBankIconUrl(String code) {
    switch (code.toUpperCase()) {
      case "BCA": return "assets/images/bank_bca.png";
      case "MANDIRI": return "assets/images/bank_mandiri.png";
      case "BNI": return "assets/images/bank_bni.png";
      case "BRI": return "assets/images/bank_bri.png";
      case "QRIS": return "assets/images/bank_qris.png";
      case "GOPAY": return "https://upload.wikimedia.org/wikipedia/commons/8/86/Gopay_logo.svg";
      case "OVO": return "https://upload.wikimedia.org/wikipedia/commons/e/eb/Logo_ovo_purple.svg";
      case "DANA": return "https://upload.wikimedia.org/wikipedia/commons/7/72/Logo_dana_blue.svg";
      case "SHOPEEPAY": return "https://upload.wikimedia.org/wikipedia/commons/0/0e/Shopee_logo.svg";
      default: return "assets/images/logo.png";
    }
  }

  Widget _paymentOption(String name, String iconUrl, IconData fallbackIcon, {bool isQris = false}) {
    bool isSelected = _selectedMethod == name;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = name),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2980B9).withValues(alpha: 0.05) : Colors.white,
          border: Border.all(color: isSelected ? const Color(0xFF2980B9) : Colors.grey.shade200, width: isSelected ? 1.5 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 48, height: 32,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(6)),
              child: iconUrl.endsWith('.svg')
                  ? SvgPicture.network(
                      iconUrl,
                      fit: BoxFit.contain,
                      placeholderBuilder: (ctx) => Icon(fallbackIcon, color: Colors.grey, size: 20),
                    )
                  : iconUrl.startsWith('http')
                      ? CachedNetworkImage(imageUrl: 
                          iconUrl,
                          fit: BoxFit.contain,
                          errorWidget: (context, url, error) => Icon(fallbackIcon, color: Colors.grey, size: 20),
                        )
                      : Image.asset(
                          iconUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Icon(fallbackIcon, color: Colors.grey, size: 20),
                        ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: TextStyle(fontSize: 14, fontWeight: isSelected ? FontWeight.bold : FontWeight.w600, color: const Color(0xFF1A1A2E))),
                  if (isQris) const Text("Scan via BCA, Mandiri, dll", style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: Color(0xFF2980B9), size: 20)
            else const Icon(Icons.circle_outlined, color: Colors.grey, size: 20)
          ],
        ),
      ),
    );
  }
}
