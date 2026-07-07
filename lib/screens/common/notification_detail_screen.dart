import 'package:flutter/material.dart';

class NotificationDetailScreen extends StatelessWidget {
  final String type;
  final String title;
  final String body;
  final String time;
  final IconData icon;
  final Color color;

  const NotificationDetailScreen({
    super.key,
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Detail Notifikasi", style: TextStyle(color: Color(0xFF2C3E50), fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF2C3E50)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Pesan",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    body,
                    style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 24),
                  _buildDynamicContent(context),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text("Kembali", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    if (type.startsWith('promo_')) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withValues(alpha: 0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        child: Column(
          children: [
            Icon(icon, size: 60, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
              child: Text(time, style: const TextStyle(fontSize: 12, color: Colors.white)),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, size: 40, color: color),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 8),
          Text(time, style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  Widget _buildDynamicContent(BuildContext context) {
    if (type == 'promo_flashsale') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
        child: Row(
          children: [
            const Icon(Icons.timer, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Berakhir Dalam", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                  Text("02 Jam : 15 Menit : 45 Detik", style: TextStyle(color: Colors.red.shade700)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: const Text("Cek Sekarang", style: TextStyle(color: Colors.white, fontSize: 12)),
            )
          ],
        ),
      );
    } else if (type == 'promo_cashback') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.shade200)),
        child: Row(
          children: [
            const Icon(Icons.card_giftcard, color: Colors.green),
            const SizedBox(width: 12),
            const Expanded(
              child: Text("Klaim Voucher Cashback Anda sekarang juga sebelum kehabisan!", style: TextStyle(color: Colors.green)),
            ),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: const Text("Klaim", style: TextStyle(color: Colors.white, fontSize: 12)),
            )
          ],
        ),
      );
    } else if (type == 'promo_discount') {
       return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.shade200)),
        child: Row(
          children: [
            const Icon(Icons.local_shipping, color: Colors.blue),
            const SizedBox(width: 12),
            const Expanded(
              child: Text("Nikmati gratis ongkir ke seluruh Indonesia!", style: TextStyle(color: Colors.blue)),
            ),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: const Text("Pakai", style: TextStyle(color: Colors.white, fontSize: 12)),
            )
          ],
        ),
      );
    } else if (type.startsWith('transaction_')) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Status Pesanan", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.check_circle, color: type == 'transaction_success' || type == 'transaction_arrived' ? Colors.green : Colors.grey, size: 20),
                const SizedBox(width: 8),
                const Text("Pesanan Dibuat"),
              ],
            ),
            Container(margin: const EdgeInsets.only(left: 9), height: 20, width: 2, color: Colors.grey.shade300),
            Row(
              children: [
                Icon(Icons.check_circle, color: type == 'transaction_shipped' || type == 'transaction_arrived' ? Colors.green : Colors.grey, size: 20),
                const SizedBox(width: 8),
                const Text("Sedang Dikirim"),
              ],
            ),
            Container(margin: const EdgeInsets.only(left: 9), height: 20, width: 2, color: Colors.grey.shade300),
            Row(
              children: [
                Icon(Icons.check_circle, color: type == 'transaction_arrived' ? Colors.green : Colors.grey, size: 20),
                const SizedBox(width: 8),
                const Text("Pesanan Tiba"),
              ],
            ),
          ],
        ),
      );
    }
    return const SizedBox();
  }
}
