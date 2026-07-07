import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/db_helper.dart';
import 'product_detail_screen.dart';
import 'checkout_screen.dart';
import '../common/main_navigation.dart';
import '../../services/api_service.dart';

const _navy = Color(0xFF1B2838);
const _navyLight = Color(0xFF2C3E50);
const _accentOrange = Color(0xFF2980B9);
const _bgColor = Color(0xFFF0F2F5);
const _headerGradient = LinearGradient(
  colors: [Color(0xFF1B2838), Color(0xFF2980B9)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

class KeranjangScreen extends StatefulWidget {
  const KeranjangScreen({super.key});

  @override
  State<KeranjangScreen> createState() => _KeranjangScreenState();
}

class _KeranjangScreenState extends State<KeranjangScreen> {
  List<Map<String, dynamic>> _cartItems = [];
  Set<int> _selectedIds = {};
  bool _isLoading = true;
  String? _errorMessage;
  int _totalHarga = 0;

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final token = await DbHelper.getToken();
    if (token == null) {
      if (mounted) {
        setState(() {
          _errorMessage = "Silakan login terlebih dahulu untuk mengakses keranjang.";
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final items = await DbHelper.getCart();

      if (_cartItems.isEmpty && items.isNotEmpty) {
        _selectedIds = items.map((e) => e['id'] as int).toSet();
      } else {
        final currentIds = items.map((e) => e['id'] as int).toSet();
        _selectedIds.retainAll(currentIds);
      }

      _calculateTotal(items);
      if (mounted) {
        setState(() {
          _cartItems = items;
          _errorMessage = null;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Gagal memuat keranjang. Silakan mulai ulang aplikasi.";
          _isLoading = false;
        });
      }
    }
  }

  void _calculateTotal(List<Map<String, dynamic>> items) {
    int total = 0;
    for (var item in items) {
      if (_selectedIds.contains(item['id'])) {
        total += (item['harga'] as int) * (item['jumlah'] as int);
      }
    }
    _totalHarga = total;
  }

  void _toggleSelection(int id, bool? value) {
    setState(() {
      if (value == true) {
        _selectedIds.add(id);
      } else {
        _selectedIds.remove(id);
      }
      _calculateTotal(_cartItems);
    });
  }

  void _toggleAll(bool? value) {
    setState(() {
      if (value == true) {
        _selectedIds = _cartItems.map((e) => e['id'] as int).toSet();
      } else {
        _selectedIds.clear();
      }
      _calculateTotal(_cartItems);
    });
  }

  Future<void> _removeItem(int id) async {
    await DbHelper.removeFromCart(id);
    _loadCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Column(
        children: [
          // Curved gradient header
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: _headerGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                child: Row(
                  children: [
                    const Text(
                      'Keranjang',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            '${_cartItems.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Body content
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadCart,
              color: _accentOrange,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: _accentOrange))
                  : _errorMessage != null
                      ? _buildErrorState()
                      : _cartItems.isEmpty
                          ? _buildEmptyState()
                          : _buildCartContent(),
            ),
          ),
          
          if (!_isLoading && _cartItems.isNotEmpty) _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Icon(Icons.lock_outline, size: 50, color: Colors.red.withValues(alpha: 0.5)),
        ),
        const SizedBox(height: 24),
        Text(
          "Akses Terkunci",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _errorMessage!,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey.shade500,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 32),
        Container(
          decoration: BoxDecoration(
            gradient: _headerGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _navy.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/login'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              "Masuk / Daftar Akun",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.1),
        Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: _navy.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 60,
              color: _navy.withValues(alpha: 0.25),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          "Keranjang Masih Kosong",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _navyLight,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Yuk hunting barang unik dari luar kota atau luar negeri!",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 32),
        Center(
          child: Container(
            decoration: BoxDecoration(
              gradient: _headerGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _navy.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const MainNavigation()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.explore),
              label: const Text(
                "Jelajahi Katalog",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCartContent() {
    try {
      // Kelompokkan barang berdasarkan nama jastiper
      Map<String, List<Map<String, dynamic>>> groupedItems = {};
      for (var item in _cartItems) {
        String jastiper = item['jastiper_nama']?.toString() ?? 'Jastiper Tidak Diketahui';
        if (!groupedItems.containsKey(jastiper)) {
          groupedItems[jastiper] = [];
        }
        groupedItems[jastiper]!.add(item);
      }

      final groups = groupedItems.entries.toList();

      return ListView(
        padding: const EdgeInsets.only(bottom: 120),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          // "Pilih Semua" row with subtle card background
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    Checkbox(
                      value: _selectedIds.length == _cartItems.length && _cartItems.isNotEmpty,
                      onChanged: _toggleAll,
                      activeColor: _navyLight,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                    const Text(
                      "Pilih Semua",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _navyLight,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Text(
                        '${_selectedIds.length} dipilih',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          // Cart items grouped list
          ...groups.map((group) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildJastiperGroup(group.key, group.value),
            );
          }),
        ],
      );
    } catch (e, stackTrace) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Terjadi kesalahan saat merender keranjang:\n$e\n$stackTrace",
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      );
    }
  }

  Widget _buildJastiperGroup(String jastiperName, List<Map<String, dynamic>> items) {
    // Cek apakah semua item di grup ini terpilih
    bool allGroupSelected = items.every((item) => _selectedIds.contains(item['id']));

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Toko
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 16, 4),
            child: Row(
              children: [
                Checkbox(
                  value: allGroupSelected,
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        for (var item in items) {
                          _selectedIds.add(item['id']);
                        }
                      } else {
                        for (var item in items) {
                          _selectedIds.remove(item['id']);
                        }
                      }
                      _calculateTotal(_cartItems);
                    });
                  },
                  activeColor: _navyLight,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                const Icon(Icons.storefront, color: _navy, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    jastiperName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _navy,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          // Daftar Produk di Toko ini
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: items.map((item) {
                // Return item card but without the outer Container margin/boxshadow to make it clean inside the group
                return _buildCartItemCard(item, grouped: true);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemCard(Map<String, dynamic> item, {bool grouped = false}) {
    return Container(
      margin: EdgeInsets.only(bottom: grouped ? 12 : 16),
      decoration: grouped ? null : BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () async {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => const Center(child: CircularProgressIndicator()),
            );
            try {
              final res = await ApiService.getProductDetail(item['product_id']);
              Navigator.pop(context); // tutup loading
              if (res['success'] == true) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: res['data']))).then((_) => _loadCart());
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memuat detail produk')));
              }
            } catch (e) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Terjadi kesalahan jaringan')));
            }
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Checkbox with navy color
                Checkbox(
                  value: _selectedIds.contains(item['id']),
                  onChanged: (v) => _toggleSelection(item['id'], v),
                  activeColor: _navyLight,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                // Product image with rounded corners and grey background
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    image: item['gambar'] != null && item['gambar'] != ''
                        ? DecorationImage(
                            image: CachedNetworkImageProvider(
                              item['gambar'].toString().startsWith('http')
                                  ? item['gambar']
                                  : '${ApiService.baseUrl.replaceAll('/api', '/storage/')}${item['gambar']}',
                            ),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: (item['gambar'] == null || item['gambar'] == '')
                      ? Icon(Icons.shopping_bag_outlined, size: 30, color: _navy.withValues(alpha: 0.3))
                      : null,
                ),
                const SizedBox(width: 14),
                // Product info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['nama_barang'] ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (item['varian'] != null && item['varian'].toString().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Text(
                            "Varian: ${item['varian']}",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        "Rp ${_formatPrice((item['harga'] ?? 0) as int)} x ${item['jumlah']}",
                        style: const TextStyle(
                          color: _accentOrange,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Delete icon with red pastel rounded square background
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () => _removeItem(item['id']),
                      borderRadius: BorderRadius.circular(12),
                      child: Icon(
                        Icons.delete_outline,
                        color: Colors.red.withValues(alpha: 0.7),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: 24,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, -8),
          )
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Total Tagihan",
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Rp ${_formatPrice(_totalHarga)}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: _accentOrange,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: _headerGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _navy.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () {
                  if (_selectedIds.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("Pilih barang terlebih dahulu"),
                        backgroundColor: _navy,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                    return;
                  }

                  // Construct dummy product for checkout
                  String? firstImage;
                  try {
                    final firstSelected = _cartItems.firstWhere((item) => _selectedIds.contains(item['id']));
                    firstImage = firstSelected['gambar'];
                  } catch (e) {}

                  final cartProduct = {
                    'id': 999,
                    'nama_barang': 'Pembayaran Keranjang (${_selectedIds.length} item)',
                    'harga_jual': _totalHarga,
                    'jastiper': {'name': 'Multi Jastiper'},
                    'gambar': firstImage,
                  };
                  
                  final selectedCartItems = _cartItems
                      .where((item) => _selectedIds.contains(item['id']))
                      .map((item) => {
                            "product_id": item['product_id'],
                            "jumlah": item['jumlah'],
                            "cart_id": item['id'],
                            if (item['varian'] != null) "varian": item['varian'],
                            "nama_barang": item['nama_barang'],
                            "gambar": item['gambar'],
                            "harga_jual": item['harga_jual'],
                          })
                      .toList();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CheckoutScreen(
                        product: cartProduct,
                        cartItems: selectedCartItems,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.shopping_cart_checkout, size: 20),
                    SizedBox(width: 8),
                    Text(
                      "Checkout",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
