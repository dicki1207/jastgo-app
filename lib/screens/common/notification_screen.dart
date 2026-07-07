// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/db_helper.dart';
import '../../services/api_service.dart';
import 'order_detail_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _isLoading = true;
  bool _isLoggedIn = false;
  List<dynamic> _notifications = [];

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final token = await DbHelper.getToken();
    if (mounted) {
      setState(() {
        _isLoggedIn = token != null;
      });
      if (_isLoggedIn) {
        _fetchNotifications(token!);
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchNotifications(String token) async {
    try {
      final res = await ApiService.getNotifications(token);
      if (res['success'] == true) {
        if (mounted) {
          setState(() {
            _notifications = res['data'];
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onNotificationTap(Map<String, dynamic> notif) async {
    final pesananId = notif['pesanan_id'];
    
    // Mark as read in backend
    final token = await DbHelper.getToken();
    if (token != null && notif['id'] != null) {
      ApiService.markNotificationAsRead(token, notif['id'].toString());
      setState(() {
        notif['read_at'] = DateTime.now().toIso8601String();
      });
    }

    if (pesananId != null) {
      if (!context.mounted) return;
      // Show loading
      showDialog(
        context: context, 
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator())
      );
      
      try {
        final res = await ApiService.getPesananById(pesananId);
        if (mounted) Navigator.pop(context); // close loading

        if (res['success'] == true && res['data'] != null) {
          final pesanan = res['data'];
          if (mounted) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailScreen(
              resi: pesanan['no_resi'] ?? 'Belum ada resi',
              itemName: pesanan['detail_pesanans'] != null && pesanan['detail_pesanans'].isNotEmpty 
                  ? pesanan['detail_pesanans'][0]['barang']['nama_barang'] ?? 'Produk'
                  : 'Produk',
              status: pesanan['status_pesanan'] ?? 'DIPROSES',
              method: pesanan['payment_method'] ?? 'Transfer',
              paidAmount: pesanan['total_harga'] != null ? double.tryParse(pesanan['total_harga'].toString())?.toInt() ?? 0 : 0,
              orderId: pesanan['id'],
              invoiceNumber: pesanan['invoice_number'] ?? '-',
              imageUrl: (pesanan['detail_pesanans'] != null && pesanan['detail_pesanans'].isNotEmpty && pesanan['detail_pesanans'][0]['barang'] != null)
                  ? pesanan['detail_pesanans'][0]['barang']['foto_url'] : null,
              alamatPengiriman: pesanan['alamat_pengiriman'],
              catatan: pesanan['catatan'],
              paymentMethod: pesanan['jenis_pembayaran'],
              baseAmount: pesanan['base_amount'] != null ? double.parse(pesanan['base_amount'].toString()).toInt() : (pesanan['total_harga'] != null ? double.tryParse(pesanan['total_harga'].toString())?.toInt() ?? 0 : 0),
              adminFee: pesanan['admin_fee'] != null ? double.parse(pesanan['admin_fee'].toString()).toInt() : 0,
            )));
          }
        } else {
          Fluttertoast.showToast(msg: "Pesanan tidak ditemukan");
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context);
          Fluttertoast.showToast(msg: "Gagal memuat detail pesanan");
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: AppBar(
          title: const Text("Notifikasi", style: TextStyle(color: Color(0xFF2C3E50), fontWeight: FontWeight.w600)),
          backgroundColor: Colors.white, elevation: 0.5,
          iconTheme: const IconThemeData(color: Color(0xFF2C3E50)),
          bottom: _isLoggedIn ? TabBar(
            labelColor: const Color(0xFF2C3E50),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFF2C3E50),
            indicatorWeight: 2.5,
            labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            tabs: [
              Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.receipt_long, size: 16), const SizedBox(width: 6), const Text("Transaksi"),
              ])),
              Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.campaign_outlined, size: 16), const SizedBox(width: 6), const Text("Promo"),
              ])),
            ],
          ) : null,
        ),
        body: _isLoading 
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF2980B9)))
            : !_isLoggedIn
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(32),
                    children: [
                      const SizedBox(height: 100),
                      Icon(Icons.lock_outline, size: 100, color: Colors.grey.shade300),
                      const SizedBox(height: 24),
                      Text("Akses Terkunci", textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                      const SizedBox(height: 12),
                      Text("Silakan login terlebih dahulu untuk melihat notifikasi terbaru Anda.", textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.grey.shade500, height: 1.5)),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () => Navigator.pushNamed(context, '/login').then((_) => _checkLoginStatus()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C3E50),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text("Masuk / Daftar Akun", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  )
                : TabBarView(
                    children: [
                      // Tab Transaksi
                      RefreshIndicator(
                        color: const Color(0xFF2C3E50),
                        onRefresh: () async {
                          final token = await DbHelper.getToken();
                          if (token != null) await _fetchNotifications(token);
                        },
                        child: _notifications.isEmpty 
                        ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          children: [
                            const SizedBox(height: 100),
                            Center(
                              child: Column(
                                children: [
                                  Icon(Icons.receipt_long, size: 80, color: Colors.grey.shade300),
                                  const SizedBox(height: 16),
                                  Text("Belum ada notifikasi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                                  const SizedBox(height: 8),
                                  Text("Notifikasi transaksi Anda akan muncul di sini.", style: TextStyle(color: Colors.grey.shade500)),
                                ],
                              ),
                            ),
                          ],
                        )
                        : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: _notifications.length,
                          itemBuilder: (context, index) {
                            final notif = _notifications[index];
                            bool isRead = notif['read_at'] != null;
                            return GestureDetector(
                              onTap: () => _onNotificationTap(notif),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isRead ? Colors.white : Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.notifications_active, color: isRead ? Colors.grey : const Color(0xFF2980B9), size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        notif['jenis_notifikasi'] ?? 'Notifikasi',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey.shade800),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    notif['pesan'] ?? '',
                                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    notif['created_at'] ?? '',
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        ),
                      ),

                      // Tab Promo
                      RefreshIndicator(
                        color: const Color(0xFF2C3E50),
                        onRefresh: () async => await Future.delayed(const Duration(seconds: 1)),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          children: [
                            const SizedBox(height: 100),
                            Center(
                              child: Column(
                                children: [
                                  Icon(Icons.campaign_outlined, size: 80, color: Colors.grey.shade300),
                                  const SizedBox(height: 16),
                                  Text("Belum ada promo", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                                  const SizedBox(height: 8),
                                  Text("Promo menarik akan segera hadir.", style: TextStyle(color: Colors.grey.shade500)),
                                ],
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
}
