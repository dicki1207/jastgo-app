import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';
import '../chat/chat_detail_screen.dart';
import 'product_detail_screen.dart';


class JastiperStorefrontScreen extends StatefulWidget {
  final Map<String, dynamic> jastiper;
  const JastiperStorefrontScreen({super.key, required this.jastiper});

  @override
  State<JastiperStorefrontScreen> createState() => _JastiperStorefrontScreenState();
}

class _JastiperStorefrontScreenState extends State<JastiperStorefrontScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  Map<String, dynamic> _ulasanData = {};
  bool _isLoadingUlasan = true;
  List<dynamic> _products = [];
  bool _isLoadingProducts = true;
  String _selectedRatingFilter = "Semua"; // Filter State
  bool _isOwnStore = false;
  
  bool _isFollowing = false;
  int _followersCount = 0;

  static const Color _navy = Color(0xFF1B2838);
  static const Color _navyLight = Color(0xFF2C3E50);
  static const Color _accentOrange = Color(0xFF2980B9);
  static const Color _bgColor = Color(0xFFF0F2F5);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _animController.forward();
    
    // Inisialisasi state follower
    _followersCount = widget.jastiper['followers_count'] ?? 0;
    _isFollowing = widget.jastiper['is_followed'] ?? false;

    _fetchUlasan();
    _fetchProducts();
    _checkIfOwnStore();
    _fetchJastiperProfile();
  }

  Future<void> _fetchJastiperProfile() async {
    try {
      final jastiperId = int.tryParse(widget.jastiper['id']?.toString() ?? '0') ?? 0;
      if (jastiperId == 0) return;
      final res = await ApiService.getJastiperProfile(jastiperId);
      if (res['success'] == true && res['data'] != null) {
        if (mounted) {
          setState(() {
            _followersCount = res['data']['followers_count'] ?? 0;
            _isFollowing = res['data']['is_followed'] ?? false;
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _checkIfOwnStore() async {
    try {
      final token = await DbHelper.getToken();
      if (token != null) {
        final profileRes = await ApiService.getProfile(token);
        if (profileRes['success'] == true && profileRes['data'] != null) {
          final userId = profileRes['data']['user'] != null 
              ? profileRes['data']['user']['id'] 
              : profileRes['data']['id'];
          final jastiperUserId = int.tryParse(widget.jastiper['user_id']?.toString() ?? '0') ?? 0;
          if (mounted && userId == jastiperUserId) {
            setState(() {
              _isOwnStore = true;
            });
          }
        }
      }
    } catch (_) {}
  }

  Future<void> _toggleFollow() async {
    final jastiperId = int.tryParse(widget.jastiper['id']?.toString() ?? '0') ?? 0;
    if (jastiperId == 0) return;

    final wasFollowing = _isFollowing;
    setState(() {
      _isFollowing = !wasFollowing;
      _followersCount += wasFollowing ? -1 : 1;
    });

    try {
      wasFollowing 
          ? await ApiService.unfollowJastiper(jastiperId)
          : await ApiService.followJastiper(jastiperId);
      
      // Jika res ada message tapi bukan berhasil (meski status code 200, atau api error throw)
      // _processResponse melempar Exception jika status >= 300
    } catch (e) {
      setState(() {
        _isFollowing = wasFollowing;
        _followersCount += wasFollowing ? 1 : -1;
      });
      String errMsg = e.toString().replaceAll("Exception: ", "");
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $errMsg"), backgroundColor: Colors.red));
    }
  }

  Future<void> _fetchProducts() async {
    try {
      final jastiperId = widget.jastiper['id'] ?? widget.jastiper['jastiper_id'] ?? 1;
      final response = await ApiService.getProducts(jastiperId: int.tryParse(jastiperId.toString()) ?? 1);
      if (mounted) {
        setState(() {
          _products = response['data'] ?? [];
          _isLoadingProducts = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingProducts = false);
      }
    }
  }

  Future<void> _fetchUlasan() async {
    try {
      final jastiperId = widget.jastiper['id'] ?? widget.jastiper['jastiper_id'] ?? 1;
      final data = await ApiService.getJastiperUlasan(int.tryParse(jastiperId.toString()) ?? 1);
      if (mounted) {
        setState(() {
          _ulasanData = data;
          _isLoadingUlasan = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingUlasan = false);
      }
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  String? _getProfileImage(String? path) {
    if (path == null) return null;
    if (path.startsWith('http')) return path;
    final base = ApiService.baseUrl.replaceAll('/api', '');
    return '$base/storage/$path';
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  @override
  Widget build(BuildContext context) {
    final jastiper = widget.jastiper;
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, {
          'is_followed': _isFollowing,
          'followers_count': _followersCount,
        });
        return false;
      },
      child: Scaffold(
        backgroundColor: _bgColor,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Profile Header with Parallax & Fade In
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              stretch: true,
              backgroundColor: _navy,
              iconTheme: const IconThemeData(color: Colors.white),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Navigator.pop(context, {
                    'is_followed': _isFollowing,
                    'followers_count': _followersCount,
                  });
                },
              ),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Cover Image or Gradient Background
                  if (jastiper['foto_cover'] != null)
                    CachedNetworkImage(
                      imageUrl: _getProfileImage(jastiper['foto_cover']) ?? '',
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: _navy),
                      errorWidget: (context, url, error) => Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [_navy, Color(0xFF2980B9)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_navy, Color(0xFF2980B9)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  // Gradient Overlay for text readability
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          _navy.withValues(alpha: 0.2),
                          _navy.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                  ),
                  // Decorative Pattern (Optional)
                  Positioned(
                    right: -50,
                    top: -50,
                    child: Icon(Icons.shopping_bag_rounded, size: 200, color: Colors.white.withValues(alpha: 0.05)),
                  ),
                  Positioned(
                    left: -30,
                    bottom: -20,
                    child: Icon(Icons.storefront_rounded, size: 150, color: Colors.white.withValues(alpha: 0.05)),
                  ),
                  SafeArea(
                    child: FadeTransition(
                      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.0, 0.5, curve: Curves.easeOut))),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          // Avatar with pulse effect
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(colors: [_accentOrange, Color(0xFF2980B9)]),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 15, spreadRadius: 2),
                              ],
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: CircleAvatar(
                                radius: 40,
                                backgroundColor: Colors.white,
                                backgroundImage: () {
                                  if (jastiper['user'] != null && jastiper['user']['avatar'] != null) {
                                    return CachedNetworkImageProvider(_getProfileImage(jastiper['user']['avatar'])!);
                                  }
                                  return null;
                                }(),
                                child: (jastiper['user'] == null || jastiper['user']['avatar'] == null) 
                                    ? const Icon(Icons.store_rounded, size: 40, color: _navyLight) 
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            jastiper['nama_toko'] ?? jastiper['user']?['name'] ?? jastiper['name'] ?? "Toko Jastip", 
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 0.5, shadows: [Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))])
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.people_alt_rounded, color: Colors.white, size: 16),
                                const SizedBox(width: 6),
                                Text("$_followersCount Pengikut", style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                                if (_followersCount >= 10) ...[
                                  const SizedBox(width: 10),
                                  Container(width: 1, height: 12, color: Colors.white.withValues(alpha: 0.5)),
                                  const SizedBox(width: 10),
                                  const Icon(Icons.verified_rounded, color: Colors.white, size: 16),
                                  const SizedBox(width: 4),
                                  const Text("Verified", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                                ]
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Animated Chat & Follow Buttons
                          if (!_isOwnStore)
                            SlideTransition(
                              position: Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.2, 0.7, curve: Curves.easeOutBack))),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(context, PageRouteBuilder(
                                        pageBuilder: (context, animation, secondaryAnimation) => ChatDetailScreen(
                                          contactId: int.tryParse(widget.jastiper['user_id']?.toString() ?? '0') ?? 0,
                                          contactName: (widget.jastiper['nama_toko'] ?? widget.jastiper['name'] ?? "Jastiper").toString(),
                                          avatarUrl: (widget.jastiper['user'] != null && widget.jastiper['user']['avatar'] != null) 
                                              ? _getProfileImage(widget.jastiper['user']['avatar']) 
                                              : null,
                                        ),
                                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                          return FadeTransition(opacity: animation, child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(animation), child: child));
                                        },
                                      ));
                                    },
                                    icon: const Icon(Icons.chat_bubble_rounded, size: 18),
                                    label: const Text("Chat", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: _navyLight,
                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                      elevation: 8,
                                      shadowColor: Colors.black.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton.icon(
                                    onPressed: _toggleFollow,
                                    icon: Icon(_isFollowing ? Icons.check_circle_rounded : Icons.person_add_alt_1_rounded, size: 18),
                                    label: Text(_isFollowing ? "Mengikuti" : "Ikuti", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _isFollowing ? Colors.transparent : const Color(0xFF2980B9),
                                      foregroundColor: Colors.white,
                                      side: _isFollowing ? const BorderSide(color: Colors.white) : BorderSide.none,
                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                      elevation: 8,
                                      shadowColor: Colors.black.withValues(alpha: 0.3),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Stats Section Animated
          SliverToBoxAdapter(
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.3, 0.8, curve: Curves.easeOut))),
              child: FadeTransition(
                opacity: Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.3, 0.8, curve: Curves.easeOut))),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 8))],
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _isLoadingUlasan ? const CircularProgressIndicator() : _buildStatItem(Icons.star_rounded, _ulasanData['average_rating']?.toString() ?? "0.0", "Rating", Colors.orange),
                      _buildDivider(),
                      _isLoadingUlasan ? const CircularProgressIndicator() : _buildStatItem(Icons.rate_review_rounded, _ulasanData['total_reviews']?.toString() ?? "0", "Ulasan", Colors.blue),
                      _buildDivider(),
                      _buildStatItem(Icons.thumb_up_rounded, "98%", "Kepuasan", Colors.green),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bio Section Animated
          SliverToBoxAdapter(
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.4, 0.9, curve: Curves.easeOut))),
              child: FadeTransition(
                opacity: Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.4, 0.9, curve: Curves.easeOut))),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade100),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 8))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: _navyLight.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.info_outline_rounded, color: _navyLight, size: 20),
                          ),
                          const SizedBox(width: 12),
                          const Text("Tentang Toko", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _navyLight)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (jastiper['kota_toko'] != null && jastiper['kota_toko'].toString().isNotEmpty) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_city_rounded, color: Colors.grey, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(jastiper['kota_toko'], style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w600))),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (jastiper['alamat_toko'] != null && jastiper['alamat_toko'].toString().isNotEmpty) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_rounded, color: Colors.grey, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(jastiper['alamat_toko'], style: TextStyle(fontSize: 13, color: Colors.grey.shade700))),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        (jastiper['deskripsi_toko'] != null && jastiper['deskripsi_toko'].toString().isNotEmpty)
                            ? jastiper['deskripsi_toko']
                            : "Halo! Selamat datang di toko jastip kami. Kami siap membantu membelikan barang impian Anda dengan aman dan terpercaya. Hubungi kami jika ada request khusus ya!",
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade800, height: 1.6),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Product Grid Title
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.6, 1.0, curve: Curves.easeOut))),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Row(
                  children: [
                    const Icon(Icons.grid_view_rounded, size: 22, color: _navyLight),
                    const SizedBox(width: 10),
                    const Text("Katalog Barang PO", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _navyLight)),
                  ],
                ),
              ),
            ),
          ),

          // Animated Staggered Grid
          _isLoadingProducts 
          ? const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          : _products.isEmpty
          ? const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: Text("Belum ada produk.", style: TextStyle(color: Colors.grey))),
              ),
            )
          : SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = _products[index];
                
                final delay = 0.6 + (index * 0.1);
                final end = (delay + 0.3).clamp(0.0, 1.0);
                
                return FadeTransition(
                  opacity: Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Interval(delay, end, curve: Curves.easeOut))),
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(CurvedAnimation(parent: _animController, curve: Interval(delay, end, curve: Curves.easeOut))),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: item)));
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 8))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 4,
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                child: CachedNetworkImage(
                                  imageUrl: item['foto_url'] ?? item['gambar'] ?? 'https://via.placeholder.com/400',
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(color: Colors.grey[200], child: const Center(child: CircularProgressIndicator())),
                                  errorWidget: (context, url, error) => Container(color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey)),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      item['nama_barang'] ?? item['name'] ?? '',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _navyLight),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      "Rp ${_formatPrice(double.tryParse(item['harga']?.toString() ?? item['harga_jual']?.toString() ?? '0')?.toInt() ?? 0)}",
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: _accentOrange),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }, childCount: _products.length),
            ),
          ),

          // Ulasan Section
          if (!_isLoadingUlasan && _ulasanData['data'] != null && (_ulasanData['data'] as List).isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
                child: Row(
                  children: [
                    const Icon(Icons.rate_review_rounded, size: 22, color: _navyLight),
                    const SizedBox(width: 10),
                    const Text("Ulasan Pembeli", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _navyLight)),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ["Semua", "5", "4", "3", "2", "1"].map((rating) {
                      bool isSelected = _selectedRatingFilter == rating;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Row(
                            children: [
                              if (rating != "Semua") const Icon(Icons.star_rounded, size: 14, color: Colors.orange),
                              if (rating != "Semua") const SizedBox(width: 4),
                              Text(rating == "Semua" ? "Semua" : "Bintang $rating"),
                            ],
                          ),
                          selected: isSelected,
                          onSelected: (val) {
                            setState(() {
                              _selectedRatingFilter = rating;
                            });
                          },
                          selectedColor: _accentOrange.withValues(alpha: 0.2),
                          labelStyle: TextStyle(color: isSelected ? _accentOrange : Colors.grey.shade700, fontWeight: FontWeight.bold),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? _accentOrange : Colors.grey.shade300)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            Builder(
              builder: (context) {
                final allUlasan = (_ulasanData['data'] as List).where((u) {
                  if (_selectedRatingFilter == "Semua") return true;
                  return u['rating'].toString() == _selectedRatingFilter;
                }).toList();
                
                final displayCount = allUlasan.length > 3 ? 3 : allUlasan.length;

                if (allUlasan.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(child: Text("Belum ada ulasan untuk filter ini", style: TextStyle(color: Colors.grey.shade500))),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == displayCount) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: OutlinedButton(
                            onPressed: () {
                              _showAllReviewsBottomSheet(allUlasan);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _navyLight,
                              side: const BorderSide(color: _navyLight),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text("Lihat Semua ${allUlasan.length} Ulasan"),
                          ),
                        );
                      }

                      final ulasan = allUlasan[index];
                      return _buildUlasanCard(ulasan);
                    },
                    childCount: displayCount + (allUlasan.length > 3 ? 1 : 0),
                  ),
                );
              }
            ),
          ],
          
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label, Color iconColor) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        const SizedBox(height: 10),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: _navyLight)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildDivider() => Container(width: 1, height: 50, color: Colors.grey.shade200);

  Widget _buildUlasanCard(dynamic ulasan) {
    final user = ulasan['user'] ?? {};
    final int rating = int.tryParse(ulasan['rating'].toString()) ?? 5;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 8))],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.grey.shade100,
                backgroundImage: user['avatar'] != null ? CachedNetworkImageProvider(_getProfileImage(user['avatar'])!) : null,
                child: user['avatar'] == null ? const Icon(Icons.person_rounded, size: 20, color: Colors.grey) : null,
              ),
              const SizedBox(width: 12),
              Text(user['name'] ?? 'Anonim', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: _navyLight)),
              const Spacer(),
              Row(
                children: List.generate(5, (starIndex) {
                  return Icon(
                    starIndex < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: Colors.orange,
                    size: 16,
                  );
                }),
              ),
            ],
          ),
          if (ulasan['komentar'] != null && ulasan['komentar'].toString().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(ulasan['komentar'], style: TextStyle(color: Colors.grey.shade800, fontSize: 14, height: 1.5)),
          ],
          if (ulasan['foto_ulasan_url'] != null) ...[
            Builder(
              builder: (context) {
                List urls = [];
                if (ulasan['foto_ulasan_url'] is String) {
                  if (ulasan['foto_ulasan_url'].toString().isNotEmpty) {
                    urls = [ulasan['foto_ulasan_url']];
                  }
                } else if (ulasan['foto_ulasan_url'] is List) {
                  urls = ulasan['foto_ulasan_url'];
                }
                
                if (urls.isEmpty) return const SizedBox.shrink();
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    if (urls.length == 1)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: urls[0].toString(),
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            height: 180,
                            color: Colors.grey.shade200,
                            child: const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))),
                          ),
                          errorWidget: (context, url, error) => const SizedBox.shrink(),
                        ),
                      )
                    else
                      SizedBox(
                        height: 120,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: urls.length,
                          separatorBuilder: (context, index) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: urls[index].toString(),
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  width: 120,
                                  height: 120,
                                  color: Colors.grey.shade200,
                                  child: const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                                ),
                                errorWidget: (context, url, error) => const SizedBox.shrink(),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              }
            ),
          ],
          const SizedBox(height: 12),
          Text(
            ulasan['created_at'] != null ? ulasan['created_at'].toString().substring(0, 10) : '',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _showAllReviewsBottomSheet(List<dynamic> allUlasan) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: _bgColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 16),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
              const Text("Semua Ulasan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _navyLight)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: allUlasan.length,
                  itemBuilder: (context, index) {
                    return _buildUlasanCard(allUlasan[index]);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

