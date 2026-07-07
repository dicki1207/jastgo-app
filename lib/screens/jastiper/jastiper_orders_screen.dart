import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';
import 'jastiper_update_status.dart';

class JastiperOrdersScreen extends StatefulWidget {
  const JastiperOrdersScreen({super.key});

  @override
  State<JastiperOrdersScreen> createState() => _JastiperOrdersScreenState();
}

class _JastiperOrdersScreenState extends State<JastiperOrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _allOrders = [];
  bool _isLoading = true;

  static const Color _navy = Color(0xFF1B2838);
  static const Color _navyLight = Color(0xFF2C3E50);
  static const Color _accentOrange = Color(0xFF2980B9);
  static const Color _bgColor = Color(0xFFF0F2F5);

  final List<String> _tabs = [
    "Semua",
    "Belum Bayar",
    "Perlu Diproses",
    "Dikirim",
    "Komplain",
    "Batal"
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
    _fetchOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchOrders() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.getJastiperOrders();
      if (res['success'] == true) {
        setState(() {
          _allOrders = res['data'];
        });
      }
    } catch (e) {
      // Ignore
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<dynamic> _getFilteredOrders(String tabLabel) {
    if (tabLabel == "Semua") return _allOrders;
    if (tabLabel == "Belum Bayar") {
      return _allOrders.where((o) => o['status_pesanan'] == 'MENUNGGU_PEMBAYARAN').toList();
    }
    if (tabLabel == "Perlu Diproses") {
      return _allOrders.where((o) => o['status_pesanan'] == 'DIPROSES').toList();
    }
    if (tabLabel == "Dikirim") {
      return _allOrders.where((o) => o['status_pesanan'] == 'DIKIRIM').toList();
    }
    if (tabLabel == "Komplain") {
      return _allOrders.where((o) => o['status_pesanan'] == 'KOMPLAIN').toList();
    }
    if (tabLabel == "Batal") {
      return _allOrders.where((o) => o['status_pesanan'].toString().contains('BATAL')).toList();
    }
    return _allOrders;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text("Semua Pesanan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        backgroundColor: _navy,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: _accentOrange,
          indicatorWeight: 3,
          labelColor: _accentOrange,
          unselectedLabelColor: Colors.white.withValues(alpha: 0.7),
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tab) {
          final filtered = _getFilteredOrders(tab);
          return RefreshIndicator(
            onRefresh: _fetchOrders,
            color: _accentOrange,
            child: _buildOrderList(filtered),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOrderList(List<dynamic> orders) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: _navy));
    }
    if (orders.isEmpty) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text("Tidak ada pesanan", style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          )
        ],
      );
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        return _buildOrderCard(context, orders[index]);
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, dynamic order) {
    final buyer = order['user'] != null ? order['user']['name'] ?? 'Pembeli' : 'Pembeli';
    final itemsList = order['detail_pesanans'] != null ? order['detail_pesanans'] as List<dynamic> : [];
    
    String itemStr = 'Barang Jastip';
    if (itemsList.isNotEmpty) {
      final firstItem = itemsList[0];
      if (firstItem != null && firstItem['barang'] != null && firstItem['barang']['nama_barang'] != null) {
        itemStr = firstItem['barang']['nama_barang'];
      }
    }
    
    final status = order['status_pesanan'] ?? 'UNKNOWN';
    bool isAlert = status == 'MENUNGGU_PEMBAYARAN' || status == 'DIPROSES' || status == 'KOMPLAIN';
    
    String statusStr = status.replaceAll('_', ' ');
    if (status == 'KOMPLAIN' && order['komplain'] != null) {
      statusStr = 'KOMPLAIN (${order['komplain']['status']})'.replaceAll('_', ' ');
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: _navy.withValues(alpha: 0.08),
                        child: const Icon(Icons.person, size: 18, color: _navy),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(buyer, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: _navyLight), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isAlert ? _accentOrange.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(statusStr, style: TextStyle(fontSize: 10, color: isAlert ? _accentOrange : Colors.green.shade700, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _bgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.shopping_bag_outlined, color: Colors.grey.shade500, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(itemStr, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: _navyLight))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (order['komplain'] != null && order['komplain']['status'] == 'RETUR_DIKIRIM') ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(8)),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Color(0xFFE65100)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text("Pembeli telah mengirimkan retur barang.", style: TextStyle(color: Color(0xFFE65100), fontSize: 13, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text("Resi Retur: ${order['komplain']['resi_retur'] ?? '-'}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              final token = await DbHelper.getToken();
                              if (token == null) return;

                              final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
                              if (pickedFile == null) {
                                // ignore: use_build_context_synchronously
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Batal. Anda wajib memilih foto bukti.")));
                                return;
                              }

                              // ignore: use_build_context_synchronously
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text("Kirim Bukti Bantahan?"),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.file(File(pickedFile.path), height: 150, fit: BoxFit.cover),
                                      const SizedBox(height: 12),
                                      const Text("Foto ini akan dikirim ke Admin sebagai bukti bahwa barang retur tidak sesuai (batal retur).", style: TextStyle(fontSize: 13)),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
                                    ElevatedButton(
                                      onPressed: () async {
                                        Navigator.pop(ctx);
                                        // ignore: use_build_context_synchronously
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mengajukan sengketa...")));
                                        final res = await ApiService.tolakRetur(token, order['komplain']['id'], pickedFile.path);
                                        if (res['success'] == true) {
                                          // ignore: use_build_context_synchronously
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sengketa diajukan. Menunggu Admin.")));
                                          _fetchOrders();
                                        } else {
                                          // ignore: use_build_context_synchronously
                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Gagal')));
                                        }
                                      },
                                      child: const Text("Ya, Kirim"),
                                    ),
                                  ],
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFFE65100),
                              side: const BorderSide(color: Color(0xFFE65100)),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text("Tolak", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              final token = await DbHelper.getToken();
                              if (token == null) return;
                              // ignore: use_build_context_synchronously
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Menerima retur...")));
                              
                              final res = await ApiService.terimaRetur(token, order['komplain']['id']);
                              if (res['success'] == true) {
                                // ignore: use_build_context_synchronously
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Diterima. Menunggu Refund Admin.")));
                                _fetchOrders();
                              } else {
                                // ignore: use_build_context_synchronously
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Gagal menerima retur')));
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE65100),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text("Terima", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            ],
            if (status.toUpperCase() == 'DIPROSES')
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => JastiperUpdateStatus(
                      pesananId: order['id'],
                      currentStatus: status,
                      noResi: order['no_resi'],
                      alamatPengiriman: order['alamat_pengiriman'],
                      catatan: order['catatan'],
                      items: itemsList,
                    ))).then((_) {
                      _fetchOrders();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Perbarui Status Pesanan", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

