import 'package:flutter/material.dart';
import 'dart:async';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';
import '../buyer/midtrans_payment_screen.dart';
import '../buyer/waiting_payment_screen.dart';
import '../buyer/review_screen.dart';
import 'order_detail_screen.dart';

const _navy = Color(0xFF1B2838);
const _navyLight = Color(0xFF2C3E50);
const _accentOrange = Color(0xFF2980B9);
const _bgColor = Color(0xFFF0F2F5);

class TransaksiScreen extends StatefulWidget {
  const TransaksiScreen({super.key});

  @override
  State<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends State<TransaksiScreen> {
  List<dynamic> _pesanans = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _currentFilter = 'SEMUA';

  final List<Map<String, String>> _filters = [
    {'label': 'Semua', 'value': 'SEMUA'},
    {'label': 'Belum Bayar', 'value': 'MENUNGGU_PEMBAYARAN'},
    {'label': 'Diproses', 'value': 'DIPROSES'},
    {'label': 'Dikirim', 'value': 'DIKIRIM'},
    {'label': 'Selesai', 'value': 'SELESAI'},
    {'label': 'Dibatalkan', 'value': 'DIBATALKAN'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchTransaksi();
  }

  Future<void> _fetchTransaksi() async {
    setState(() => _isLoading = true);
    try {
      final token = await DbHelper.getToken();
      if (token == null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = "Silakan login terlebih dahulu untuk melihat transaksi.";
          });
        }
        return;
      }

      final res = await ApiService.getPesanan(token, status: _currentFilter);
      if (res['success'] == true && mounted) {
        setState(() {
          _pesanans = res['data'];
          _isLoading = false;
          _errorMessage = null;
        });
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = "Gagal memuat pesanan, sesi Anda mungkin telah berakhir.";
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Column(
        children: [
          // Premium Curved Header with Integrated Filter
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
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Pesanan Saya',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Glassmorphism Filter Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _currentFilter,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _navyLight),
                          style: const TextStyle(
                            color: _navyLight,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          dropdownColor: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          items: _filters.map((filter) {
                            return DropdownMenuItem<String>(
                              value: filter['value'],
                              child: Text(filter['label']!),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _currentFilter = newValue;
                              });
                              _fetchTransaksi();
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchTransaksi,
              color: _accentOrange,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: _accentOrange))
                  : _errorMessage != null
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(32),
                          children: [
                            const SizedBox(height: 100),
                            Icon(Icons.lock_outline_rounded, size: 100, color: Colors.grey.shade400),
                            const SizedBox(height: 24),
                            Text("Akses Terkunci", textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                            const SizedBox(height: 12),
                            Text("$_errorMessage", textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.grey.shade500, height: 1.5)),
                            const SizedBox(height: 32),
                            ElevatedButton(
                              onPressed: () => Navigator.pushNamed(context, '/login'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _navyLight,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: const Text("Masuk / Daftar Akun", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        )
                      : _pesanans.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(32),
                              children: [
                                const SizedBox(height: 100),
                                Icon(Icons.receipt_long_rounded, size: 100, color: Colors.grey.shade400),
                                const SizedBox(height: 24),
                                Text("Belum Ada Pesanan", textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                                const SizedBox(height: 12),
                                Text("Anda belum pernah melakukan pesanan atau pesanan di filter ini kosong.", textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.grey.shade500, height: 1.5)),
                              ],
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: _pesanans.length,
                              itemBuilder: (context, index) {
                                return OrderCard(
                                  pesanan: _pesanans[index], 
                                  index: index,
                                  onRefresh: _fetchTransaksi,
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderCard extends StatefulWidget {
  final dynamic pesanan;
  final int index;
  final VoidCallback onRefresh;
  
  const OrderCard({super.key, required this.pesanan, required this.index, required this.onRefresh});

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  Timer? _timer;
  Duration _timeLeft = Duration.zero;
  bool _isExpired = false;

  @override
  void initState() {
    super.initState();
    _checkExpiry();
  }

  void _checkExpiry() {
    final p = widget.pesanan;
    String status = p['status_pesanan'] ?? 'PROSES';

    if (status == 'MENUNGGU_PEMBAYARAN') {
      DateTime createdAt;
      if (p['created_at'] != null) {
        createdAt = DateTime.parse(p['created_at']);
      } else {
        createdAt = DateTime.now().subtract(const Duration(hours: 23, minutes: 50)); 
      }

      final expiryTime = createdAt.add(const Duration(hours: 24));
      
      _updateTimeLeft(expiryTime);

      if (!_isExpired) {
        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          _updateTimeLeft(expiryTime);
        });
      }
    }
  }

  void _updateTimeLeft(DateTime expiryTime) {
    final now = DateTime.now();
    if (now.isAfter(expiryTime)) {
      if (mounted) {
        setState(() {
          _isExpired = true;
          _timeLeft = Duration.zero;
        });
      }
      _timer?.cancel();
    } else {
      if (mounted) {
        setState(() {
          _timeLeft = expiryTime.difference(now);
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pesanan;
    
    final String invoice = p['invoice_number'] ?? 'JSTG-${p['id']}982${widget.index}1';
    final List<dynamic> items = p['detail_pesanans'] ?? p['items'] ?? [];
    final String title = items.isNotEmpty 
        ? (items[0]['barang'] != null ? items[0]['barang']['nama_barang'] : items[0]['nama_barang'] ?? 'Produk')
        : p['jastiper']?['nama_toko'] ?? 'Barang Jastip #${p['id']}';
    final String paymentType = p['jenis_pembayaran'] ?? 'Lunas (Full Payment)';
    final String priceStr = p['total_harga'].toString();
    final int priceInt = double.tryParse(priceStr)?.toInt() ?? 0;
    
    String status = p['status_pesanan'] ?? 'PROSES';

    if (status == 'MENUNGGU_PEMBAYARAN' && _isExpired) {
      status = 'BATAL_SISTEM';
    }

    Color statusColor;
    String statusText;
    
    if (status == 'SELESAI') {
      statusColor = Colors.green;
      statusText = "Pesanan Selesai";
    } else if (status == 'MENUNGGU_PEMBAYARAN') {
      statusColor = Colors.orange;
      statusText = "Belum Bayar";
    } else if (status == 'MENUNGGU_KONFIRMASI_ADMIN') {
      statusColor = Colors.amber.shade700;
      statusText = "Menunggu Konfirmasi";
    } else if (status == 'DIBATALKAN' || status == 'DIBATALKAN_REFUND' || status == 'BATAL_SISTEM') {
      statusColor = Colors.red;
      if (status == 'BATAL_SISTEM') {
        statusText = "Batal (Waktu Habis)";
      } else if (status == 'DIBATALKAN_REFUND') {
        statusText = "Batal (Refund)";
      } else {
        statusText = "Dibatalkan";
      }
    } else if (status == 'DIKIRIM') {
      statusColor = Colors.blue;
      statusText = "Sedang Dikirim";
    } else if (status == 'SIAP_DIKIRIM') {
      statusColor = Colors.lightBlue;
      statusText = "Siap Dikirim";
    } else if (status == 'KOMPLAIN') {
      statusColor = Colors.redAccent;
      statusText = "Diklaim / Komplain";
    } else {
      statusColor = _accentOrange;
      statusText = "Sedang Diproses";
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailScreen(
              resi: p['no_resi']?.toString() ?? '-',
              itemName: title,
              status: statusText,
              rawStatus: p['status_pesanan'] ?? statusText,
              method: p['jasa_pengiriman'] ?? 'JNE',
              paidAmount: priceInt,
              orderId: p['id'],
              invoiceNumber: invoice,
              imageUrl: (items.isNotEmpty && items[0]['barang'] != null)
                  ? items[0]['barang']['foto_url'] ?? items[0]['foto_url']
                  : (items.isNotEmpty) ? items[0]['foto_url'] : null,
              komplain: p['komplain'],
              alamatPengiriman: p['alamat_pengiriman'],
              catatan: p['catatan'],
              paymentMethod: paymentType,
              baseAmount: p['base_amount'] != null ? double.parse(p['base_amount'].toString()).toInt() : priceInt,
              adminFee: p['admin_fee'] != null ? double.parse(p['admin_fee'].toString()).toInt() : 0,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.receipt_long_rounded, size: 16, color: _navyLight),
                    const SizedBox(width: 6),
                    Text(
                      invoice,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _navyLight, letterSpacing: 0.5),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.w700, fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _navyLight),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    paymentType,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  "Rp ${priceStr.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: _navyLight),
                ),
              ],
            ),
            
            if (status == 'DIKIRIM' && p['no_resi'] != null && p['no_resi'].toString().isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("No. Resi:", style: TextStyle(fontSize: 13, color: Colors.blue, fontWeight: FontWeight.bold)),
                    Text(
                      p['no_resi'].toString(),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.blueAccent),
                    ),
                  ],
                ),
              ),
            ],
            
            if (status == 'MENUNGGU_PEMBAYARAN' && !_isExpired) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.timer_outlined, color: Colors.orange, size: 16),
                        SizedBox(width: 6),
                        Text("Sisa Waktu:", style: TextStyle(fontSize: 13, color: Colors.orange, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Text(
                      "${_timeLeft.inHours.toString().padLeft(2, '0')} : ${(_timeLeft.inMinutes % 60).toString().padLeft(2, '0')} : ${(_timeLeft.inSeconds % 60).toString().padLeft(2, '0')}",
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.deepOrange),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        DateTime createdAt = p['created_at'] != null ? DateTime.parse(p['created_at']) : DateTime.now().subtract(const Duration(hours: 23, minutes: 50));
                        DateTime expiryTime = createdAt.add(const Duration(hours: 24));
                        
                        String inv = p['invoice_number']?.toString() ?? '';
                        if (inv.isEmpty) {
                          inv = p['id']?.toString() ?? '';
                        }
                        
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MidtransPaymentScreen(
                              baseAmount: priceInt, 
                              expiryTime: expiryTime,
                              invoiceNumber: inv,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _navyLight,
                        side: const BorderSide(color: _navyLight, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12)
                      ),
                      child: const Text("Ubah Pembayaran", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          DateTime createdAt = p['created_at'] != null ? DateTime.parse(p['created_at']) : DateTime.now().subtract(const Duration(hours: 23, minutes: 50));
                          DateTime expiryTime = createdAt.add(const Duration(hours: 24));
                          
                          String snap = p['snap_token'] ?? '';
                          String pm = (p['jenis_pembayaran'] ?? '').toLowerCase();
                          
                          String? va;
                          String? qr;
                          String? deep;
                          
                          if (pm == 'qris') {
                            qr = snap;
                          } else if (pm == 'gopay' || pm == 'shopeepay') {
                            deep = snap;
                          } else {
                            va = snap.replaceAll('DUMMY-', '');
                          }
                          
                          String inv = p['invoice_number']?.toString() ?? '';
                          if (inv.isEmpty) {
                            inv = p['id']?.toString() ?? '';
                          }

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WaitingPaymentScreen(
                                snapToken: snap,
                                invoiceNumber: inv,
                                totalAmount: priceInt,
                                paymentMethod: p['jenis_pembayaran'] ?? 'Transfer Bank',
                                vaNumber: va,
                                qrUrl: qr,
                                deeplink: deep,
                                expiryTime: expiryTime,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [_navy, Color(0xFF2980B9)]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text("Bayar Sekarang", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if ((p['status_pesanan'] == 'SELESAI') && (p['has_reviewed'] == false || p['has_reviewed'] == 0)) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final jastiperName = p['jastiper']?['nama_toko'] ?? 'Jastiper';
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReviewScreen(pesananId: p['id'], jastiperName: jastiperName),
                      ),
                    );
                    if (result == true) {
                      widget.onRefresh();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accentOrange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12)
                  ),
                  child: const Text("Beri Ulasan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              )
            ]
          ],
        ),
      ),
    );
  }
}

