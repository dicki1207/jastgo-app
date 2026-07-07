import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';
import 'product_detail_screen.dart';
import '../common/notification_screen.dart';
import '../common/network_error_screen.dart';
import 'request_barang/my_requests_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  List<dynamic> _products = [];
  List<dynamic> _filteredProducts = [];
  bool _isLoading = true;
  String? _error;

  // Design tokens
  static const Color _navy = Color(0xFF1B2838);
  static const Color _navyLight = Color(0xFF2C3E50);
  static const Color _primaryBlue = Color(0xFF2980B9);
  static const Color _bgColor = Color(0xFFF0F2F5);

  String _searchQuery = '';
  int? _selectedKategoriId;
  String _sortOrder = '';
  int _unreadNotifCount = 0;

  List<dynamic> _kategoriList = [];

  final PageController _pageController = PageController(viewportFraction: 0.92);
  int _currentBannerIndex = 0;
  Timer? _timer;

  // Animation controllers
  late AnimationController _headerAnimController;
  late Animation<double> _headerSlide;

  @override
  void initState() {
    super.initState();
    _headerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _headerSlide = CurvedAnimation(parent: _headerAnimController, curve: Curves.easeOutCubic);
    _headerAnimController.forward();

    _fetchProducts();
    _timer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      if (_currentBannerIndex < 2) {
        _currentBannerIndex++;
      } else {
        _currentBannerIndex = 0;
      }
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentBannerIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _headerAnimController.dispose();
    super.dispose();
  }

  Future<void> _fetchProducts() async {
    try {
      final token = await DbHelper.getToken();
      final catData = await ApiService.getCategories();

      final data = await ApiService.getProducts(
        search: _searchQuery,
        kategoriId: _selectedKategoriId,
        sort: _sortOrder,
      );

      int unread = 0;
      if (token != null) {
        unread = await ApiService.getUnreadNotificationCount(token);
      }
      if (mounted) {
        
    setState(() {

          _unreadNotifCount = unread;
          _kategoriList = catData;
          _products = data['data'] ?? [];
          _filteredProducts = _products;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        
    setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _applyFilters() {
    _fetchProducts();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi ☀️';
    if (hour < 15) return 'Selamat Siang 🌤️';
    if (hour < 18) return 'Selamat Sore 🌅';
    return 'Selamat Malam 🌙';
  }

  // Category icon mapping
  IconData _getCategoryIcon(String? nama) {
    final lower = (nama ?? '').toLowerCase();
    if (lower.contains('makanan') || lower.contains('food')) return Icons.fastfood_rounded;
    if (lower.contains('minuman') || lower.contains('drink')) return Icons.local_cafe_rounded;
    if (lower.contains('fashion') || lower.contains('pakaian')) return Icons.checkroom_rounded;
    if (lower.contains('elektronik') || lower.contains('gadget')) return Icons.devices_rounded;
    if (lower.contains('kosmetik') || lower.contains('beauty')) return Icons.face_retouching_natural_rounded;
    if (lower.contains('obat') || lower.contains('kesehatan')) return Icons.medical_services_rounded;
    if (lower.contains('mainan') || lower.contains('toy')) return Icons.toys_rounded;
    if (lower.contains('buku') || lower.contains('book')) return Icons.menu_book_rounded;
    return Icons.category_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      floatingActionButton: _buildFAB(),
      body: RefreshIndicator(
        onRefresh: _fetchProducts,
        color: _primaryBlue,
        displacement: 100,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            // ── Curved Header ──
            SliverToBoxAdapter(child: _buildHeader()),
            // ── Category Pills ──
            SliverToBoxAdapter(child: _buildCategoryPills()),
            // ── Banner Carousel ──
            SliverToBoxAdapter(child: _buildBannerCarousel()),
            // ── Section Title ──
            SliverToBoxAdapter(child: _buildSectionTitle()),
            // ── Product Grid ──
            _buildProductArea(),
            // ── Footer ──
            SliverToBoxAdapter(child: _buildFooter()),
          ],
        ),
      ),
    );
  }

  // ╔══════════════════════════════════════════╗
  // ║           HEADER + SEARCH               ║
  // ╚══════════════════════════════════════════╝
  Widget _buildHeader() {
    return FadeTransition(
      opacity: _headerSlide,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1B2838), Color(0xFF2980B9)],
          ),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(32),
            bottomRight: Radius.circular(32),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Logo + Notification
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Image.asset(
                            'assets/images/logo.png',
                            height: 28,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.shopping_bag, color: Colors.white, size: 28),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text('JastGo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22, letterSpacing: 0.5)),
                      ],
                    ),
                    // Notification bell
                    _buildNotificationBell(),
                  ],
                ),
                const SizedBox(height: 20),
                // Greeting
                Text(_greeting(), style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                const Text('Mau nitip apa hari ini?', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 18),
                // Glassmorphism Search Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                      ),
                      child: TextField(
                        onChanged: (val) {
                          _searchQuery = val.toLowerCase();
                          _applyFilters();
                        },
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'Cari barang jastip...',
                          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 14),
                          prefixIcon: Icon(Icons.search_rounded, color: Colors.white.withValues(alpha: 0.7)),
                          suffixIcon: _buildSortChip(),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 15),
                        ),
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

  Widget _buildNotificationBell() {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationScreen()))
            .then((_) => _fetchProducts());
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 24),
            if (_unreadNotifCount > 0)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Color(0xFFE74C3C), shape: BoxShape.circle),
                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                  child: Center(
                    child: Text(
                      _unreadNotifCount > 99 ? '99+' : _unreadNotifCount.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortChip() {
    return GestureDetector(
      onTap: _showSortBottomSheet,
      child: Container(
        margin: const EdgeInsets.only(right: 6, top: 6, bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.swap_vert_rounded, color: Colors.white.withValues(alpha: 0.8), size: 16),
            const SizedBox(width: 4),
            Text(
              _sortOrder == 'harga_terendah' ? 'Murah' : _sortOrder == 'harga_tertinggi' ? 'Mahal' : 'Urut',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 16),
              const Text('Urutkan Berdasarkan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _sortTile('Default', '', Icons.sort_rounded),
              _sortTile('Harga Terendah', 'harga_terendah', Icons.arrow_downward_rounded),
              _sortTile('Harga Tertinggi', 'harga_tertinggi', Icons.arrow_upward_rounded),
            ],
          ),
        );
      },
    );
  }

  Widget _sortTile(String title, String value, IconData icon) {
    final isSelected = _sortOrder == value;
    return ListTile(
      leading: Icon(icon, color: isSelected ? _primaryBlue : Colors.grey),
      title: Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? _primaryBlue : Colors.black87)),
      trailing: isSelected ? const Icon(Icons.check_circle, color: _primaryBlue) : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: isSelected ? _primaryBlue.withValues(alpha: 0.08) : null,
      onTap: () {
        
    setState(() {
          _sortOrder = value;
          _applyFilters();
        });
        Navigator.pop(context);
      },
    );
  }

  // ╔══════════════════════════════════════════╗
  // ║          CATEGORY PILLS                 ║
  // ╚══════════════════════════════════════════╝
  Widget _buildCategoryPills() {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 4),
      child: SizedBox(
        height: 46,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            _categoryChip(null, 'Semua', Icons.apps_rounded),
            ..._kategoriList.whereType<Map<String, dynamic>>().map((k) {
              return _categoryChip(k['id'], k['nama'] ?? '', _getCategoryIcon(k['nama']));
            }),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip(int? id, String name, IconData icon) {
    final isSelected = _selectedKategoriId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              
    setState(() {
                _selectedKategoriId = id;
                _applyFilters();
              });
            },
            borderRadius: BorderRadius.circular(24),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? _navyLight : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: isSelected ? _navyLight : Colors.grey.shade300),
                boxShadow: isSelected
                    ? [BoxShadow(color: _navyLight.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))]
                    : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 4, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  Icon(icon, size: 16, color: isSelected ? Colors.white : _navyLight),
                  const SizedBox(width: 6),
                  Text(
                    name,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ╔══════════════════════════════════════════╗
  // ║          BANNER CAROUSEL                ║
  // ╚══════════════════════════════════════════╝
  Widget _buildBannerCarousel() {
    final banners = [
      _BannerData('Gratis Ongkir! 🚚', 'Untuk pesanan pertamamu', [const Color(0xFF6C5CE7), const Color(0xFFA29BFE)], Icons.local_shipping_rounded),
      _BannerData('Flash Sale ✨', 'Diskon hingga 50%', [const Color(0xFFE17055), const Color(0xFFFAB1A0)], Icons.flash_on_rounded),
      _BannerData('Cashback 💰', 'Pakai e-wallet favorit', [const Color(0xFF00B894), const Color(0xFF55EFC4)], Icons.account_balance_wallet_rounded),
    ];

    return Column(
      children: [
        const SizedBox(height: 16),
        SizedBox(
          height: 140,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentBannerIndex = index),
            itemCount: banners.length,
            itemBuilder: (context, index) {
              final b = banners[index];
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: b.colors),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: b.colors.first.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 6)),
                  ],
                ),
                child: Stack(
                  children: [
                    // Background decorative circles
                    Positioned(right: -20, top: -20, child: Icon(b.icon, size: 120, color: Colors.white.withValues(alpha: 0.08))),
                    Positioned(right: 20, bottom: 20, child: Icon(b.icon, size: 50, color: Colors.white.withValues(alpha: 0.25))),
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(b.title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 0.3)),
                          const SizedBox(height: 6),
                          Text(b.subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Dot indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(banners.length, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _currentBannerIndex == index ? 28 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentBannerIndex == index ? _navyLight : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ╔══════════════════════════════════════════╗
  // ║          SECTION TITLE + SORT           ║
  // ╚══════════════════════════════════════════╝
  Widget _buildSectionTitle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  color: _primaryBlue,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              const Text('Open PO Terbaru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _navy)),
            ],
          ),
          Text('${_filteredProducts.length} barang', style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // ╔══════════════════════════════════════════╗
  // ║          PRODUCT GRID AREA              ║
  // ╚══════════════════════════════════════════╝
  Widget _buildProductArea() {
    if (_isLoading) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(strokeWidth: 3, color: _navyLight, backgroundColor: Colors.grey.shade200),
              ),
              const SizedBox(height: 16),
              Text('Memuat barang...', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: NetworkErrorScreen(
          onRetry: () {
            
    setState(() {
              _error = null;
              _isLoading = true;
            });
            _fetchProducts();
          },
          errorMessage: _error,
        ),
      );
    }

    if (_filteredProducts.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox_rounded, size: 64, color: Colors.grey.shade300),
              const SizedBox(height: 12),
              Text('Belum ada barang jastip', style: TextStyle(color: Colors.grey.shade500, fontSize: 15, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.58,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final product = _filteredProducts[index];
            return _AnimatedProductCard(
              index: index,
              child: _buildProductCard(product),
            );
          },
          childCount: _filteredProducts.length,
        ),
      ),
    );
  }

  Widget _buildProductCard(dynamic product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailScreen(product: product)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image ──
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF5F6FA),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                    ),
                    child: Hero(
                      tag: 'product-image-${product['id']}',
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                        child: product['gambar'] != null
                            ? CachedNetworkImage(imageUrl: 
                                product['gambar'],
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorWidget: (context, url, error) => const Center(child: Icon(Icons.shopping_bag_outlined, size: 40, color: Colors.black26)),
                              )
                            : const Center(child: Icon(Icons.shopping_bag_outlined, size: 40, color: Colors.black26)),
                      ),
                    ),
                  ),
                  // Category badge (top-left)
                  if (product['kategori'] != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _navy.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product['kategori']?['nama'] ?? '',
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // ✨ Details ✨
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['nama_barang'] ?? 'Unknown Product',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87, height: 1.3),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.storefront_rounded, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            product['jastiper']?['nama_toko'] ?? 'Unknown Store',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Rp ${_formatPrice(product['harga']?.toString() ?? '0')}",
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: _primaryBlue),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Stok: ${product['stok'] ?? 0}",
                                style: TextStyle(fontSize: 10, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Add to Cart button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          // Navigate to detail
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(product: product),
                            ),
                          ).then((_) => _fetchProducts());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _navy,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          elevation: 0,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart_outlined, size: 14),
                            SizedBox(width: 6),
                            Text('Pre-Order', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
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

  // ╔══════════════════════════════════════════╗
  // ║              FAB                        ║
  // ╚══════════════════════════════════════════╝
  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () async {
        final token = await DbHelper.getToken();
        if (token == null) {
          if (mounted) {
            Navigator.pushNamed(context, '/login').then((_) => _fetchProducts());
          }
          return;
        }
        if (mounted) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const MyRequestsScreen()));
        }
      },
      backgroundColor: _primaryBlue,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add_shopping_cart_rounded),
      label: const Text('Request', style: TextStyle(fontWeight: FontWeight.w700)),
      elevation: 6,
    );
  }

  // ╔══════════════════════════════════════════╗
  // ║              FOOTER                     ║
  // ╚══════════════════════════════════════════╝
  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(seconds: 2),
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.scale(scale: 0.85 + (value * 0.15), child: child),
            );
          },
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _navyLight.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.shopping_bag_rounded, size: 28, color: _navyLight.withValues(alpha: 0.4)),
              ),
              const SizedBox(height: 8),
              Text("JastGo", style: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 1)),
              Text("Jasa titip terpercaya", style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  String _formatPrice(String priceStr) {
    final int price = double.tryParse(priceStr)?.toInt() ?? 0;
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }
}

// ── Banner Data Model ──
class _BannerData {
  final String title;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;
  _BannerData(this.title, this.subtitle, this.colors, this.icon);
}

// ── Staggered Animation Wrapper ──
class _AnimatedProductCard extends StatefulWidget {
  final int index;
  final Widget child;
  const _AnimatedProductCard({required this.index, required this.child});

  @override
  State<_AnimatedProductCard> createState() => _AnimatedProductCardState();
}

class _AnimatedProductCardState extends State<_AnimatedProductCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    // Stagger: delay based on index (capped at 6 so later items don't wait too long)
    Future.delayed(Duration(milliseconds: 80 * (widget.index.clamp(0, 6))), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: widget.child,
      ),
    );
  }
}
