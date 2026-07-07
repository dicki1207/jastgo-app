import 'package:flutter/material.dart';

const _navy = Color(0xFF1B2838);
const _navyLight = Color(0xFF2C3E50);
const _accentOrange = Color(0xFF2980B9);
const _bgColor = Color(0xFFF0F2F5);

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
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
                      'Pusat Bantuan',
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
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 15, offset: const Offset(0, 5))],
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Apa yang bisa kami bantu?",
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        prefixIcon: const Icon(Icons.search_rounded, color: _navyLight),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  const Text("Topik Populer", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: _navyLight)),
                  const SizedBox(height: 16),
                  
                  _buildFaqCard("Bagaimana cara melacak pesanan?", "Anda dapat melacak pesanan melalui menu Transaksi, lalu klik pesanan Anda untuk melihat status perjalanan secara detail."),
                  _buildFaqCard("Apa itu pembayaran Escrow?", "Escrow adalah metode pembayaran aman di mana dana Anda ditahan oleh sistem kami dan baru diteruskan ke Jastiper ketika barang sudah tiba dan sesuai."),
                  _buildFaqCard("Berapa lama proses pengiriman?", "Waktu pengiriman sangat bergantung pada Jastiper. Rata-rata memakan waktu 7 hingga 14 hari kerja untuk rute internasional."),
                  _buildFaqCard("Bagaimana cara menjadi Jastiper?", "Anda bisa mendaftar menjadi Jastiper melalui menu Profil -> Daftar Jadi Jastiper, lalu lengkapi dokumen yang diminta."),
                  
                  const SizedBox(height: 32),
                  
                  const Text("Hubungi Kami", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: _navyLight)),
                  const SizedBox(height: 16),
                  
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 15, offset: const Offset(0, 5))],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: const Color(0xFFE94560).withValues(alpha: 0.1), shape: BoxShape.circle),
                              child: const Icon(Icons.email_outlined, color: Color(0xFFE94560)),
                            ),
                            const SizedBox(width: 16),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Email Support", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _navyLight)),
                                SizedBox(height: 4),
                                Text("support@jastgo.com", style: TextStyle(color: Colors.grey)),
                              ],
                            )
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.0),
                          child: Divider(height: 1, thickness: 1),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), shape: BoxShape.circle),
                              child: const Icon(Icons.chat_bubble_outline, color: Colors.green),
                            ),
                            const SizedBox(width: 16),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("WhatsApp", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _navyLight)),
                                SizedBox(height: 4),
                                Text("0812-3456-7890", style: TextStyle(color: Colors.grey)),
                              ],
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqCard(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(question, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: _navyLight)),
          childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          iconColor: _accentOrange,
          collapsedIconColor: Colors.grey,
          children: [
            Text(answer, style: TextStyle(color: Colors.grey.shade600, height: 1.5, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
