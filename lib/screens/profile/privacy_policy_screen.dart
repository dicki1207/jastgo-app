import 'package:flutter/material.dart';

const _navy = Color(0xFF1B2838);
const _navyLight = Color(0xFF2C3E50);
const _accentOrange = Color(0xFF2980B9);
const _bgColor = Color(0xFFF0F2F5);

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  Future<void> _refresh() async {
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Column(
        children: [
          // Premium Curved Header
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_navy, Color(0xFF2980B9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Kebijakan Privasi',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              color: _accentOrange,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _navyLight.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.shield_rounded, size: 60, color: _navyLight),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "Kebijakan Privasi JastGo",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _navyLight),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Terakhir diperbarui: Juni 2026",
                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 32),
                    _buildSection(
                      "1. Pengumpulan Data Informasi",
                      "Kami mengumpulkan informasi yang Anda berikan secara langsung kepada kami, seperti saat Anda membuat atau memodifikasi akun, meminta layanan on-demand, menghubungi dukungan pelanggan, atau berkomunikasi dengan kami. Data ini termasuk nama, email, nomor telepon, dan lokasi (alamat) Anda.",
                    ),
                    _buildSection(
                      "2. Penggunaan Informasi Anda",
                      "Kami menggunakan informasi yang dikumpulkan untuk menyediakan, memelihara, dan meningkatkan layanan Jasa Titip kami. Termasuk memfasilitasi komunikasi antara pembeli dan Jastiper, memproses transaksi, dan mengirimkan pemberitahuan terkait pesanan.",
                    ),
                    _buildSection(
                      "3. Berbagi dan Pengungkapan Informasi",
                      "JastGo menghargai privasi Anda. Kami tidak akan menjual atau menyewakan informasi pribadi Anda kepada pihak ketiga. Informasi hanya dibagikan kepada Jastiper terkait pesanan yang Anda buat untuk tujuan pengiriman barang.",
                    ),
                    _buildSection(
                      "4. Keamanan Data",
                      "Kami menggunakan langkah-langkah keamanan fisik, elektronik, dan administratif yang dirancang untuk melindungi informasi Anda dari akses yang tidak sah dan hilang. Namun, tidak ada sistem transmisi internet yang 100% aman.",
                    ),
                    _buildSection(
                      "5. Perubahan Kebijakan",
                      "Kami dapat memperbarui kebijakan privasi ini dari waktu ke waktu. Jika kami melakukan perubahan signifikan, kami akan memberitahukan Anda melalui aplikasi atau email sebelum perubahan tersebut berlaku efektif.",
                    ),
                    const SizedBox(height: 16),
                    Divider(color: Colors.grey.shade200, thickness: 1.5),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        "© 2026 JastGo Application\nSemua hak dilindungi.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _navyLight.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: _navyLight),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(fontSize: 14, color: Color(0xFF4A4A4A), height: 1.6),
          ),
        ],
      ),
    );
  }
}
