import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';

import 'package:flutter_svg/flutter_svg.dart';

class JastiperSaldoScreen extends StatefulWidget {
  const JastiperSaldoScreen({super.key});

  @override
  State<JastiperSaldoScreen> createState() => _JastiperSaldoScreenState();
}

class _JastiperSaldoScreenState extends State<JastiperSaldoScreen> {
  int _saldo = 0;
  List<dynamic> _rekeningList = [];
  bool _isLoading = true;
  bool _isWithdrawing = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final token = await DbHelper.getToken();
      if (token == null) { return; }

      final resSaldo = await ApiService.getJastiperSaldo();
      if (resSaldo['success'] == true) {
        _saldo = resSaldo['data']['saldo'] ?? 0;
      }
      
      final dataRekening = await ApiService.getRekening(token);
      _rekeningList = dataRekening;
    } catch (e) {
      // ignore
    }
    if (mounted) setState(() => _isLoading = false);
  }

  void _showWithdrawalOptions() {
    if (_saldo <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saldo Anda Rp 0. Tidak ada yang bisa ditarik.')),
      );
      return;
    }

    if (_rekeningList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan tambahkan Rekening/E-Wallet terlebih dahulu melalui menu Pengaturan Rekening.')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 15),
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Pilih Tujuan Pencairan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _rekeningList.length,
                  itemBuilder: (context, index) {
                    final rek = _rekeningList[index];
                    return ListTile(
                      leading: _buildLogo(rek['nama_penyedia'] ?? ''),
                      title: Text('${rek['nama_penyedia']} - ${rek['nomor_akun']}'),
                      subtitle: Text('a.n ${rek['nama_pemilik']}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pop(context); // Tutup bottom sheet
                        _confirmWithdrawal(rek);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmWithdrawal(dynamic rekening) async {
    String bankName = rekening['nama_penyedia'] ?? '';
    String accNumber = rekening['nomor_akun'] ?? '';
    String accName = rekening['nama_pemilik'] ?? '';

    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Pencairan'),
        content: Text('Cairkan Rp ${NumberFormat.currency(locale: 'id', symbol: '', decimalDigits: 0).format(_saldo)} ke:\n\n$bankName - $accNumber\na.n $accName\n\nLanjutkan?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ya, Tarik')),
        ],
      ),
    ) ?? false;

    if (!confirm) { return; }
    if (!mounted) { return; }

    setState(() => _isWithdrawing = true);
    try {
      final res = await ApiService.withdrawSaldo(rekening['id']);
      if (!mounted) { return; }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? 'Berhasil mengajukan pencairan dana.')),
      );
      _fetchData();
    } catch (e) {
      if (!mounted) { return; }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengajukan pencairan: $e')),
      );
    }
    if (mounted) setState(() => _isWithdrawing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Saldo & Penarikan", style: TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF1A1A2E)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: const Color(0xFF1A1A2E).withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.account_balance_wallet_rounded, color: Colors.white70, size: 24),
                              const SizedBox(width: 8),
                              Text("Total Saldo (Pendapatan)", style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Rp ${NumberFormat.currency(locale: 'id', symbol: '', decimalDigits: 0).format(_saldo)}",
                            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isWithdrawing ? null : _showWithdrawalOptions,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF1A1A2E),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              child: _isWithdrawing
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Text("Tarik Dana Sekarang", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Informasi Penarikan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoItem(Icons.info_outline, "Saldo yang dapat ditarik adalah saldo dari pesanan yang sudah berstatus SELESAI."),
                    _buildInfoItem(Icons.access_time, "Proses penarikan dana memakan waktu 1x24 jam hari kerja."),
                    _buildInfoItem(Icons.account_balance, "Pastikan Anda sudah menambahkan nomor Rekening di menu profil Rekening."),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo(String code) {
    code = code.toUpperCase().trim();
    
    // Default image paths for banks
    String? assetPath;
    if (code.contains("BCA")) { assetPath = "assets/images/bank_bca.png"; }
    else if (code.contains("MANDIRI")) { assetPath = "assets/images/bank_mandiri.png"; }
    else if (code.contains("BNI")) { assetPath = "assets/images/bank_bni.png"; }
    else if (code.contains("BRI")) { assetPath = "assets/images/bank_bri.png"; }
    else if (code.contains("QRIS")) { assetPath = "assets/images/bank_qris.png"; }

    if (assetPath != null) {
      return Container(
        width: 48, height: 48,
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(8)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(assetPath, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.account_balance, color: Colors.grey)),
        ),
      );
    }

    // SVG paths for E-wallets
    String? svgPath;
    if (code.contains("GOPAY")) { svgPath = "assets/images/bank_gopay.svg"; }
    else if (code.contains("OVO")) { svgPath = "assets/images/bank_ovo.svg"; }
    else if (code.contains("DANA")) { svgPath = "assets/images/bank_dana.svg"; }

    if (svgPath != null) {
      return Container(
        width: 48, height: 48,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(8)),
        child: Center(
          child: SvgPicture.asset(
            svgPath,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    // Colors for fallback E-wallets
    Color bgColor = Colors.blueGrey;
    String shortName = code.length > 4 ? code.substring(0, 4) : code;
    
    if (code.contains("SHOPEE")) {
      bgColor = const Color(0xFFEE4D2D);
      shortName = "SPAY";
    } else if (code.contains("LINKAJA")) {
      bgColor = const Color(0xFFE20021);
      shortName = "LINK";
    }

    return Container(
      width: 48, height: 48,
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
      child: Center(
        child: Text(
          shortName,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ),
    );
  }
}
