import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'waiting_payment_screen.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';

class MidtransPaymentScreen extends StatefulWidget {
  final int baseAmount;
  final DateTime? expiryTime;
  final String? invoiceNumber;

  const MidtransPaymentScreen({
    super.key, 
    required this.baseAmount, 
    this.expiryTime,
    this.invoiceNumber
  });

  @override
  State<MidtransPaymentScreen> createState() => _MidtransPaymentScreenState();
}

class _MidtransPaymentScreenState extends State<MidtransPaymentScreen> {
  String? _selectedMethod;
  final int _adminFee = 25000;
  bool _isLoading = false;

  Future<void> _updatePesanan() async {
    if (_selectedMethod == null) return;
    if (widget.invoiceNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invoice tidak ditemukan")));
      return;
    }
    
    setState(() => _isLoading = true);
    try {
      final token = await DbHelper.getToken();
      if (token == null) throw Exception("Silakan login kembali.");

      final res = await ApiService.updatePayment(
        token: token,
        invoiceNumber: widget.invoiceNumber!,
        paymentMethod: _selectedMethod!,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (res['success'] == true) {
        String snapToken = res['data']['snap_token'] ?? '';
        String? vaNumber = res['data']['va_number'];
        String? qrUrl = res['data']['qr_url'];
        String? deeplink = res['data']['deeplink'];
        String updatedInvoice = res['data']['invoice_number'] ?? widget.invoiceNumber;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => WaitingPaymentScreen(
              snapToken: snapToken,
              invoiceNumber: updatedInvoice,
              totalAmount: widget.baseAmount,
              paymentMethod: _selectedMethod!,
              vaNumber: vaNumber,
              qrUrl: qrUrl,
              deeplink: deeplink,
              expiryTime: widget.expiryTime,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Gagal memperbarui')));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  String _getBankIconUrl(String code) {
    switch (code.toUpperCase()) {
      case "BCA": return "assets/images/bank_bca.png";
      case "MANDIRI": return "assets/images/bank_mandiri.png";
      case "BNI": return "assets/images/bank_bni.png";
      case "BRI": return "assets/images/bank_bri.png";
      case "GOPAY": return "https://upload.wikimedia.org/wikipedia/commons/8/86/Gopay_logo.svg";
      case "OVO": return "https://upload.wikimedia.org/wikipedia/commons/e/eb/Logo_ovo_purple.svg";
      case "DANA": return "https://upload.wikimedia.org/wikipedia/commons/7/72/Logo_dana_blue.svg";
      case "SHOPEEPAY": return "https://upload.wikimedia.org/wikipedia/commons/0/0e/Shopee_logo.svg";
      default: return "assets/images/logo.png";
    }
  }

  Widget _buildPaymentOption({
    required String title,
    required String methodCode,
    String? subtitle,
    bool isAssetIcon = true,
    String? assetPath,
  }) {
    final isSelected = _selectedMethod == methodCode;
    final iconUrl = assetPath ?? _getBankIconUrl(methodCode);
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = methodCode;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF2980B9) : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: const Color(0xFF2980B9).withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))]
              : [],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 32,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(6),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: iconUrl.endsWith('.svg')
                    ? SvgPicture.network(
                        iconUrl,
                        fit: BoxFit.contain,
                        placeholderBuilder: (ctx) => const Icon(Icons.account_balance_wallet, color: Colors.grey, size: 20),
                      )
                    : isAssetIcon
                        ? Image.asset(
                            iconUrl,
                            fit: BoxFit.contain,
                          )
                        : CachedNetworkImage(
                            imageUrl: iconUrl,
                            fit: BoxFit.contain,
                            errorWidget: (context, url, error) => const Icon(Icons.account_balance, color: Colors.grey),
                          ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  ]
                ],
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF2980B9) : Colors.grey.shade300,
                  width: 2,
                ),
                color: isSelected ? const Color(0xFF2980B9) : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Ubah Pembayaran", style: TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.bold, fontSize: 18)),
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
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Ringkasan Pembayaran", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Tagihan", style: TextStyle(color: Colors.grey.shade600)),
                          Text("Rp ${widget.baseAmount}", style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Biaya Admin Aplikasi", style: TextStyle(color: Colors.grey.shade600)),
                          Text("Rp $_adminFee", style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(height: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total Tagihan", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                          Text(
                            "Rp ${widget.baseAmount + _adminFee}",
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF2980B9)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                const Text("QRIS & E-Wallet", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF2C3E50))),
                const SizedBox(height: 12),
                _buildPaymentOption(
                  title: "QRIS", 
                  methodCode: "qris", 
                  subtitle: "Scan via BCA, Mandiri, dll",
                  isAssetIcon: true,
                  assetPath: "assets/images/bank_qris.png",
                ),
                _buildPaymentOption(
                  title: "GoPay", 
                  methodCode: "gopay",
                  isAssetIcon: false,
                ),
                _buildPaymentOption(
                  title: "OVO", 
                  methodCode: "ovo",
                  isAssetIcon: false,
                ),
                _buildPaymentOption(
                  title: "DANA", 
                  methodCode: "dana",
                  isAssetIcon: false,
                ),
                _buildPaymentOption(
                  title: "ShopeePay", 
                  methodCode: "shopeepay",
                  isAssetIcon: false,
                ),
                
                const SizedBox(height: 24),

                const Text("Transfer Bank (Virtual Account)", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF2C3E50))),
                const SizedBox(height: 12),
                _buildPaymentOption(title: "BCA Virtual Account", methodCode: "bca"),
                _buildPaymentOption(title: "Mandiri Virtual Account", methodCode: "mandiri"),
                _buildPaymentOption(title: "BNI Virtual Account", methodCode: "bni"),
                _buildPaymentOption(title: "BRI Virtual Account", methodCode: "bri"),
                
                const SizedBox(height: 30),
              ],
            ),
          ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _selectedMethod == null || _isLoading ? null : _updatePesanan,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2980B9),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              disabledBackgroundColor: Colors.grey.shade300,
            ),
            child: const Text("Simpan Pembayaran", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}
