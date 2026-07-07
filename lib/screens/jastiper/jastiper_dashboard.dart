import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import 'jastiper_update_status.dart';
import '../profile/rekening_screen.dart';
import 'jastiper_add_product_screen.dart';
import 'jastiper_my_products_screen.dart';
import 'jastiper_saldo_screen.dart';
import 'explore_request_screen.dart';
import '../common/notification_screen.dart';
import '../../services/db_helper.dart';
import 'jastiper_orders_screen.dart';
import '../buyer/jastiper_storefront_screen.dart';
import 'jastiper_edit_profile_screen.dart';

class JastiperDashboard extends StatefulWidget {
  const JastiperDashboard({super.key});

  @override
  State<JastiperDashboard> createState() => _JastiperDashboardState();
}

class _JastiperDashboardState extends State<JastiperDashboard> {
  int saldo = 0;
  List<dynamic> _orders = [];
  bool isLoading = true;
  int _unreadNotifCount = 0;

  // Colors based on HomeScreen
  static const Color _navy = Color(0xFF1B2838);
  static const Color _navyLight = Color(0xFF2C3E50);
  static const Color _accentOrange = Color(0xFF2980B9);
  static const Color _bgColor = Color(0xFFF0F2F5);

  @override
  void initState() {
    super.initState();
    _loadSaldo();
    _fetchOrders();
    _fetchUnreadCount();
  }

  Future<void> _fetchUnreadCount() async {
    try {
      final token = await DbHelper.getToken();
      if (token != null) {
        final count = await ApiService.getUnreadNotificationCount(token);
        if (mounted) setState(() => _unreadNotifCount = count);
      }
    } catch (_) {}
  }

  Future<void> _loadSaldo() async {
    try {
      final res = await ApiService.getJastiperSaldo();
      if (res['success'] == true) {
        setState(() {
          saldo = res['data']['saldo'] ?? 0;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchOrders() async {
    try {
      final res = await ApiService.getJastiperOrders();
      if (res['success'] == true) {
        setState(() {
          _orders = res['data'];
        });
      }
    } catch (e) {
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadSaldo();
          await _fetchOrders();
          await _fetchUnreadCount();
        },
        color: _accentOrange,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER & FLOATING SALDO
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _buildHeader(),
                  Positioned(
                    bottom: -50,
                    left: 20,
                    right: 20,
                    child: _buildSaldoCard(),
                  ),
                ],
              ),
              const SizedBox(height: 70), // Spacer for floating card
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildQuickActions(),
                    const SizedBox(height: 32),
                    const Text("Menu Lainnya", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: _navyLight)),
                    const SizedBox(height: 16),
                    _buildMenuCard(
                      icon: Icons.list_alt,
                      color: _accentOrange,
                      title: "Papan Request",
                      subtitle: "Lihat barang yang dicari pembeli",
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const ExploreRequestScreen()));
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      icon: Icons.storefront_rounded,
                      color: Colors.green,
                      title: "Tampilan Toko (Publik)",
                      subtitle: "Lihat halaman toko Anda dari sisi pembeli",
                      onTap: () async {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.white)),
                        );
                        try {
                          final token = await DbHelper.getToken();
                          if (token != null) {
                            final profileRes = await ApiService.getProfile(token);
                            if (mounted) Navigator.pop(context);
                            
                            if (profileRes['success'] == true && profileRes['data']['user'] != null && profileRes['data']['user']['jastiper'] != null) {
                              final jastiper = profileRes['data']['user']['jastiper'];
                              jastiper['user'] = profileRes['data']['user'];
                              jastiper['user_id'] = profileRes['data']['user']['id'];
                              
                              await Navigator.push(context, MaterialPageRoute(builder: (_) => JastiperStorefrontScreen(jastiper: jastiper)));
                              if (mounted) setState(() {});
                            }
                          } else {
                            if (mounted) Navigator.pop(context);
                          }
                        } catch (e) {
                          if (mounted) Navigator.pop(context);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      icon: Icons.inventory_2_outlined,
                      color: _navyLight,
                      title: "Barang Saya",
                      subtitle: "Lihat daftar barang jastip Anda",
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const JastiperMyProductsScreen()));
                      },
                    ),
                    const SizedBox(height: 32),
                    const Text("Pesanan Aktif", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: _navyLight)),
                    const SizedBox(height: 16),

                    if (isLoading)
                      const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: _navy)))
                    else if (_orders.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Column(
                            children: [
                              Icon(Icons.inbox_outlined, size: 60, color: Colors.grey.shade300),
                              const SizedBox(height: 12),
                              Text("Belum ada pesanan masuk", style: TextStyle(color: Colors.grey.shade500, fontSize: 15, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      ..._orders.take(3).map((order) => _buildOrderCard(context, order)),
                      if (_orders.length > 3)
                        Center(
                          child: TextButton.icon(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const JastiperOrdersScreen())).then((_) {
                                _fetchOrders();
                                _loadSaldo();
                              });
                            },
                            icon: const Icon(Icons.list_alt, color: _accentOrange),
                            label: Text("Lihat Semua Pesanan (${_orders.length})", style: const TextStyle(color: _accentOrange, fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ],
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(bottom: 70), // extra padding for the floating card
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_navy, Color(0xFF2980B9)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Halo, Jastiper!", style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 15, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    const Text("Siap melayani\npesanan hari ini?", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, height: 1.2)),
                  ],
                ),
              ),
              _buildNotificationBell(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationBell() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white), 
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationScreen()))
                  .then((_) => _fetchUnreadCount());
            }
          ),
        ),
        if (_unreadNotifCount > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                border: Border.all(color: _navy, width: 2),
              ),
              child: Text(
                _unreadNotifCount > 99 ? '99+' : _unreadNotifCount.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSaldoCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: _navy.withValues(alpha: 0.08), blurRadius: 24, offset: const Offset(0, 12)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.account_balance_wallet_rounded, color: _accentOrange, size: 20),
                  const SizedBox(width: 8),
                  Text("Saldo Penghasilan", style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 12),
              isLoading 
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(
                      NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(saldo),
                      style: const TextStyle(color: _navy, fontSize: 24, fontWeight: FontWeight.w900),
                    ),
            ],
          ),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_accentOrange, Color(0xFF2980B9)]),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: _accentOrange.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 5))],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JastiperSaldoScreen())).then((_) => _loadSaldo()),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Text("Tarik Dana", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: _buildActionBtn(
            icon: Icons.add_box_rounded,
            color: _navyLight,
            label: "Tambah\nBarang",
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JastiperAddProductScreen())),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildActionBtn(
            icon: Icons.credit_card_rounded,
            color: _accentOrange,
            label: "Rekening\nBank",
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RekeningScreen())),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildActionBtn(
            icon: Icons.store_mall_directory_rounded,
            color: Colors.blueAccent,
            label: "Edit\nProfil",
            onTap: () async {
              final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const JastiperEditProfileScreen()));
              if (result == true) {
                if (mounted) setState(() {});
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionBtn({required IconData icon, required Color color, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 6))],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 10),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _navyLight, height: 1.2)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({required IconData icon, required Color color, required String title, required String subtitle, required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: _navy)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400, size: 28),
              ],
            ),
          ),
        ),
      ),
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
    final isAlert = status == 'MENUNGGU_PEMBAYARAN' || status == 'DIPROSES';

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
                  child: Text(status.replaceAll('_', ' '), style: TextStyle(fontSize: 10, color: isAlert ? _accentOrange : Colors.green.shade700, fontWeight: FontWeight.w800)),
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
                      _loadSaldo();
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
