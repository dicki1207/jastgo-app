import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:ui';
import '../../services/db_helper.dart';
import 'checkout_screen.dart';
import 'jastiper_storefront_screen.dart';
import '../common/report_screen.dart';
import '../chat/chat_detail_screen.dart';
import '../../services/api_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Map<String, dynamic> _product;
  bool _isAddingToCart = false;
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _carouselTimer;
  List<String> _images = [];
  List<dynamic> _otherProducts = [];
  List<dynamic> _reviews = [];
  bool _isLoadingOtherProducts = true;

  static const Color _navy = Color(0xFF1B2838);
  static const Color _navyLight = Color(0xFF2C3E50);
  static const Color _accentOrange = Color(0xFF2980B9);

  @override
  void initState() {
    super.initState();
    _product = Map.from(widget.product);
    _setupImages();
    _startCarouselTimer();
    _fetchProductDetail();
    _fetchOtherProducts();
  }

  Future<void> _fetchProductDetail() async {
    try {
      final res = await ApiService.getProductDetail(_product['id']);
      if (res['success'] == true) {
        if (mounted) {
          setState(() {
            _product = res['data'];
            if (res['ulasans'] != null) {
              _reviews = res['ulasans'] as List;
            }
            _setupImages();
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching product detail: $e");
    }
  }

  Future<void> _fetchOtherProducts() async {
    try {
      final res = await ApiService.getProducts();
      if (res['success'] == true) {
        final allProducts = res['data'] as List;
        final filtered = allProducts.where((p) => p['id'] != _product['id']).toList();
        filtered.shuffle();
        final selected = filtered.take(4).toList();
        if (mounted) {
          setState(() {
            _otherProducts = selected;
          });
        }
      }
    } catch (e) {
      debugPrint("Error _fetchOtherProducts: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingOtherProducts = false;
        });
      }
    }
  }

  void _setupImages() {
    _images.clear();
    final imgUrl1 = _product['gambar'];
    final imgUrl2 = _product['foto_barang_2'];
    final imgUrl3 = _product['foto_barang_3'];
    
    final storageUrl = ApiService.baseUrl.replaceAll('/api', '/storage/');

    if (imgUrl1 != null && imgUrl1 != '') {
      final fullUrl1 = imgUrl1.startsWith('http') ? imgUrl1 : '$storageUrl$imgUrl1';
      _images.add(fullUrl1);
    }
    
    if (imgUrl2 != null && imgUrl2 != '') {
      final fullUrl2 = imgUrl2.startsWith('http') ? imgUrl2 : '$storageUrl$imgUrl2';
      _images.add(fullUrl2);
    }
    
    if (imgUrl3 != null && imgUrl3 != '') {
      final fullUrl3 = imgUrl3.startsWith('http') ? imgUrl3 : '$storageUrl$imgUrl3';
      _images.add(fullUrl3);
    }

    if (_images.isEmpty) {
      _images = [
        "https://picsum.photos/seed/a/400/400",
        "https://picsum.photos/seed/b/400/400",
      ];
    }
  }

  void _startCarouselTimer() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_images.isNotEmpty && _pageController.hasClients) {
        int nextPage = _currentPage + 1;
        if (nextPage >= _images.length) {
          nextPage = 0;
          _pageController.jumpToPage(nextPage);
        } else {
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutExpo,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() {});
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  void _checkLoginAndRun(VoidCallback action) async {
    final token = await DbHelper.getToken();
    if (token == null) {
      if (mounted) Navigator.pushNamed(context, '/login');
    } else {
      action();
    }
  }

  void _executeAddToCart(int qty, String? varian) async {
    final token = await DbHelper.getToken();
    if (token == null) {
      if (mounted) Navigator.pushNamed(context, '/login');
      return;
    }

    setState(() => _isAddingToCart = true);
    
    final p = _product;
    final priceStr = p['harga']?.toString() ?? p['harga_jual']?.toString() ?? '0';
    final price = double.tryParse(priceStr)?.toInt() ?? 0;
    
    try {
      await DbHelper.addToCart(
        _product['id'],
        _product['nama_barang'] ?? 'Unknown',
        price,
        jumlah: qty,
        varian: varian,
        gambar: _product['gambar'],
        jastiperNama: _product['jastiper']?['nama_toko'],
      );
      
      setState(() => _isAddingToCart = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Berhasil dimasukkan ke keranjang!"),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        ));
      }
    } catch (e) {
      setState(() => _isAddingToCart = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ));
      }
    }
  }

  void _showAddToCartBottomSheet({bool isBuyNow = false}) {
    final token = DbHelper.getToken();
    token.then((t) {
      if (t == null) {
        if (mounted) Navigator.pushNamed(context, '/login');
        return;
      }
      
      if ((_product['stok'] ?? 0) <= 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Maaf, stok barang sedang kosong.")));
        }
        return;
      }

      int qty = 1;
      Map<String, dynamic>? selectedVarianObj;
      List<Map<String, dynamic>> varianList = [];
      
      if (_product['varian'] != null && _product['varian'].toString().isNotEmpty) {
        try {
          List<dynamic> parsed = jsonDecode(_product['varian']);
          for (var v in parsed) {
            if (v is Map) {
              varianList.add({
                'nama': v['nama']?.toString() ?? '',
                'gambar': v['gambar']?.toString() ?? '',
              });
            } else {
              varianList.add({'nama': v.toString(), 'gambar': ''});
            }
          }
        } catch (_) {
          var parts = _product['varian'].toString().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
          for (var p in parts) {
            varianList.add({'nama': p, 'gambar': ''});
          }
        }
      }

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) {
          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              final priceStr = _product['harga']?.toString() ?? _product['harga_jual']?.toString() ?? '0';
              final price = double.tryParse(priceStr)?.toInt() ?? 0;
              final maxStok = _product['stok'] ?? 1;

              return Container(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: (selectedVarianObj != null && selectedVarianObj!['gambar'].toString().isNotEmpty)
                                ? CachedNetworkImage(
                                    imageUrl: selectedVarianObj!['gambar'].toString().startsWith('http') 
                                        ? selectedVarianObj!['gambar'] 
                                        : "${ApiService.baseUrl.replaceAll('/api', '')}/storage/${selectedVarianObj!['gambar']}",
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) => Container(width: 80, height: 80, color: Colors.grey.shade200, child: const Icon(Icons.broken_image)),
                                  )
                                : _images.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: _images.first,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) => Container(width: 80, height: 80, color: Colors.grey.shade200, child: const Icon(Icons.broken_image)),
                                  )
                                : Image.network(
                                    "https://via.placeholder.com/150",
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorBuilder: (c, e, s) => Container(width: 80, height: 80, color: Colors.grey.shade200, child: const Icon(Icons.image)),
                                  ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_product['nama_barang'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 8),
                                Text(
                                  NumberFormat.currency(locale: 'id', symbol: 'Rp', decimalDigits: 0).format(price),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue),
                                ),
                                const SizedBox(height: 4),
                                Text("Sisa Stok: $maxStok", style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (varianList.isNotEmpty) ...[
                        const Text("Pilih Varian:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: varianList.map((v) {
                            final isSelected = selectedVarianObj == v;
                            return InkWell(
                              onTap: () {
                                setModalState(() {
                                  selectedVarianObj = v;
                                });
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFF2C3E50).withValues(alpha: 0.1) : Colors.transparent,
                                  border: Border.all(color: isSelected ? const Color(0xFF2C3E50) : Colors.grey.shade300, width: 1.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(v['nama'], style: TextStyle(color: isSelected ? const Color(0xFF2C3E50) : Colors.grey.shade700, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],
                      const Text("Jumlah:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          IconButton(
                            onPressed: qty > 1 ? () => setModalState(() => qty--) : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: qty > 1 ? Colors.blue : Colors.grey,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                            child: Text("$qty", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          IconButton(
                            onPressed: qty < maxStok ? () => setModalState(() => qty++) : null,
                            icon: const Icon(Icons.add_circle_outline),
                            color: qty < maxStok ? Colors.blue : Colors.grey,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            if (varianList.isNotEmpty && selectedVarianObj == null) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pilih varian terlebih dahulu.")));
                              return;
                            }
                            Navigator.pop(context);
                            if (isBuyNow) {
                              // Navigasi ke Checkout Screen dengan item custom yang berisi varian dan qty
                              final customizedProduct = Map<String, dynamic>.from(_product);
                              customizedProduct['selected_varian'] = selectedVarianObj?['nama'];
                              customizedProduct['selected_qty'] = qty;
                              Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(product: customizedProduct)));
                            } else {
                              _executeAddToCart(qty, selectedVarianObj?['nama']);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2C3E50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(isBuyNow ? "Beli Sekarang" : "Masukkan Keranjang", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
          );
        }
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = _product;
    final priceStr = p['harga']?.toString() ?? p['harga_jual']?.toString() ?? '0';
    final price = double.tryParse(priceStr)?.toInt() ?? 0;
    
    final String jastiperName = p['jastiper'] != null 
        ? (p['jastiper']['nama_toko'] ?? p['jastiper']['user']?['name'] ?? p['jastiper']['name'] ?? 'JastGo Store').toString()
        : 'JastGo Store';
        
    final int jastiperId = p['jastiper'] != null ? (int.tryParse(p['jastiper']['user_id']?.toString() ?? '0') ?? 0) : 0;
        
    String? jastiperAvatar;
    if (p['jastiper'] != null) {
      if (p['jastiper']['user']?['avatar'] != null) {
        jastiperAvatar = p['jastiper']['user']['avatar'];
      }
    }

    final avatarUrl = (jastiperAvatar != null && jastiperAvatar.isNotEmpty)
        ? (jastiperAvatar.startsWith('http') ? jastiperAvatar : "${ApiService.baseUrl.replaceAll('/api', '')}/storage/$jastiperAvatar")
        : null;

    final stok = int.tryParse(p['stok']?.toString() ?? '0') ?? 0;
    final isOutOfStock = stok <= 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _refresh,
            color: _accentOrange,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Area (Premium Hero)
                  SizedBox(
                    width: double.infinity,
                    height: 420, // Slightly taller for overlap
                    child: Stack(
                      children: [
                        if (_images.isEmpty)
                          Container(
                            color: Colors.grey.shade200,
                            child: const Center(child: Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey)),
                          )
                        else
                          PageView.builder(
                            controller: _pageController,
                            onPageChanged: (index) => setState(() => _currentPage = index),
                            itemCount: _images.length,
                            itemBuilder: (context, index) {
                              return CachedNetworkImage(imageUrl: 
                                _images[index],
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) =>
                                    const Center(child: Icon(Icons.broken_image_rounded, size: 50, color: Colors.grey)),
                              );
                            },
                          ),
                        
                        // Bottom Gradient for readability and blending
                        Positioned(
                          bottom: 0, left: 0, right: 0, height: 160,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [Colors.black.withValues(alpha: 0.5), Colors.transparent],
                              ),
                            ),
                          ),
                        ),
                        
                        // Dots Indicator
                        if (_images.length > 1)
                          Positioned(
                            bottom: 40,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(_images.length, (index) {
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  width: _currentPage == index ? 24 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: _currentPage == index ? _accentOrange : Colors.white.withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                );
                              }),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  // Content Area (Overlaps the image slightly)
                  Transform.translate(
                    offset: const Offset(0, -30),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Draggable handle pill
                          Center(
                            child: Container(
                              margin: const EdgeInsets.only(top: 12, bottom: 20),
                              width: 40,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                          
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Price and Stock
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Rp ${_formatPrice(price)}",
                                      style: const TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w800,
                                        color: _navyLight,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: isOutOfStock ? Colors.red.shade50 : Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: isOutOfStock ? Colors.red.shade200 : Colors.green.shade200),
                                      ),
                                      child: Text(
                                        isOutOfStock ? "Stok Habis" : "Stok: $stok",
                                        style: TextStyle(
                                          fontSize: 13, 
                                          fontWeight: FontWeight.w700, 
                                          color: isOutOfStock ? Colors.red.shade700 : Colors.green.shade700
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                
                                // Product Title
                                Text(
                                  p['nama_barang'] ?? 'Unknown Product',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                    height: 1.4,
                                  ),
                                ),
                                
                                const SizedBox(height: 32),
                                
                                // Jastiper Info Card (Premium Glass/Neumorphic style)
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () async {
                                      if (p['jastiper'] != null) {
                                        final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => JastiperStorefrontScreen(jastiper: p['jastiper'])));
                                        if (result != null && result is Map<String, dynamic>) {
                                          if (mounted) {
                                            setState(() {
                                              _product['jastiper']['is_followed'] = result['is_followed'];
                                              _product['jastiper']['followers_count'] = result['followers_count'];
                                            });
                                          }
                                        }
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [
                                          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 8)),
                                        ],
                                        border: Border.all(color: Colors.grey.shade100),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: _navyLight, width: 2),
                                            ),
                                            child: CircleAvatar(
                                              radius: 24,
                                              backgroundColor: Colors.grey.shade100,
                                              backgroundImage: avatarUrl != null ? CachedNetworkImageProvider(avatarUrl) : null,
                                              child: avatarUrl == null ? const Icon(Icons.storefront_rounded, color: Colors.grey) : null,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  jastiperName,
                                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: _navyLight),
                                                ),
                                                const SizedBox(height: 4),
                                                Row(
                                                  children: [
                                                    Icon(Icons.verified_rounded, size: 14, color: Colors.blue.shade600),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      "Verified Jastiper",
                                                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.flag_outlined, color: Colors.grey),
                                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportScreen(targetName: jastiperName, targetUserId: jastiperId))),
                                            tooltip: 'Laporkan',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(height: 32),
                                
                                // Description
                                const Text(
                                  "Deskripsi",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _navyLight),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  (p['deskripsi'] != null && p['deskripsi'].toString().trim().isNotEmpty)
                                      ? p['deskripsi'].toString()
                                      : "Barang original dibeli langsung oleh Jastiper kami yang berpengalaman di luar negeri. Proses pengiriman estimasi memakan waktu sekitar 7-14 hari kerja setelah PO ditutup.\n\nPembayaran menggunakan sistem Escrow JastGo sehingga dana Anda 100% aman dan hanya diteruskan ke Jastiper jika barang sudah sampai.",
                                  style: TextStyle(fontSize: 15, color: Colors.grey.shade800, height: 1.6),
                                ),
                                
                                const SizedBox(height: 32),
                                
                                // Ulasan Pembelian
                                const Text(
                                  "Ulasan Pembelian",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _navyLight),
                                ),
                                const SizedBox(height: 12),
                                if (_reviews.isEmpty)
                                  Text(
                                    "Belum ada ulasan untuk barang ini.",
                                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                                  )
                                else
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: _reviews.length,
                                    separatorBuilder: (context, index) => const Divider(height: 24, thickness: 1),
                                    itemBuilder: (context, index) {
                                      final review = _reviews[index];
                                      final user = review['user'] ?? {};
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 16,
                                                backgroundImage: user['avatar'] != null 
                                                  ? CachedNetworkImageProvider(
                                                      user['avatar'].toString().startsWith('http') 
                                                        ? user['avatar'] 
                                                        : '${ApiService.baseUrl.replaceAll('/api', '/storage/')}${user['avatar']}'
                                                    )
                                                  : const AssetImage('assets/images/default_avatar.png') as ImageProvider,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(user['name'] ?? 'Anonim', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                                    Row(
                                                      children: List.generate(5, (starIndex) {
                                                        final rating = review['rating'] ?? 0;
                                                        return Icon(
                                                          starIndex < rating ? Icons.star : Icons.star_border,
                                                          color: Colors.amber,
                                                          size: 14,
                                                        );
                                                      }),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                review['tanggal_ulasan'] != null ? review['tanggal_ulasan'].toString().split('T').first : '',
                                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            review['komentar'] ?? '',
                                            style: const TextStyle(fontSize: 14, color: Colors.black87),
                                          ),
                                          if (review['foto_ulasan_url'] != null && (review['foto_ulasan_url'] as List).isNotEmpty)
                                            Container(
                                              height: 60,
                                              margin: const EdgeInsets.only(top: 8),
                                              child: ListView.builder(
                                                scrollDirection: Axis.horizontal,
                                                itemCount: (review['foto_ulasan_url'] as List).length,
                                                itemBuilder: (context, imgIndex) {
                                                  return Padding(
                                                    padding: const EdgeInsets.only(right: 8.0),
                                                    child: ClipRRect(
                                                      borderRadius: BorderRadius.circular(8),
                                                      child: CachedNetworkImage(
                                                        imageUrl: review['foto_ulasan_url'][imgIndex],
                                                        width: 60,
                                                        height: 60,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                
                                const SizedBox(height: 32),

                                // Other Products
                                const Text(
                                  "Rekomendasi Barang Lainnya",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _navyLight),
                                ),
                                const SizedBox(height: 16),
                                
                                if (_isLoadingOtherProducts)
                                  const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
                                else if (_otherProducts.isEmpty)
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24.0),
                                      child: Text("Belum ada barang lain", style: TextStyle(color: Colors.grey.shade500)),
                                    ),
                                  )
                                else
                                  GridView.builder(
                                    physics: const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    padding: EdgeInsets.zero,
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      childAspectRatio: 0.72,
                                      crossAxisSpacing: 16,
                                      mainAxisSpacing: 16,
                                    ),
                                    itemCount: _otherProducts.length,
                                    itemBuilder: (context, index) {
                                      final item = _otherProducts[index];
                                      final itemImage = item['gambar'] != null && item['gambar'].toString().isNotEmpty
                                          ? (item['gambar'].toString().startsWith('http') ? item['gambar'] : '${ApiService.baseUrl.replaceAll('/api', '/storage/')}${item['gambar']}')
                                          : "https://picsum.photos/seed/${item['id']}/200/200";

                                      return GestureDetector(
                                        onTap: () {
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(builder: (context) => ProductDetailScreen(product: item)),
                                          );
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                                            ],
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(16),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  flex: 6,
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey.shade100,
                                                      image: DecorationImage(image: CachedNetworkImageProvider(itemImage), fit: BoxFit.cover),
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 4,
                                                  child: Padding(
                                                    padding: const EdgeInsets.all(12),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        Text(
                                                          item['nama_barang'] ?? "Barang",
                                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _navyLight),
                                                          maxLines: 2,
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                        const Spacer(),
                                                        Text(
                                                          "Rp ${_formatPrice(double.tryParse(item['harga']?.toString() ?? item['harga_jual']?.toString() ?? '0')?.toInt() ?? 0)}",
                                                          style: const TextStyle(color: _accentOrange, fontWeight: FontWeight.bold, fontSize: 14),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                
                                const SizedBox(height: 120), // Bottom padding for floating bar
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
          
          // Floating Minimal Glass App Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildGlassButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
          
          // Floating Bottom Navigation Action
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 10)),
                  ],
                ),
                child: Row(
                  children: [
                    // Chat Button
                    SizedBox(
                      height: 52,
                      width: 52,
                      child: Material(
                        color: _navyLight.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            _checkLoginAndRun(() {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => ChatDetailScreen(
                                contactId: jastiperId,
                                contactName: jastiperName,
                                avatarUrl: avatarUrl,
                                productContext: {
                                  'nama_barang': widget.product['nama_barang'],
                                  'harga': widget.product['harga'],
                                  'gambar': widget.product['gambar'],
                                },
                              )));
                            });
                          },
                          child: const Icon(Icons.chat_bubble_outline_rounded, color: _navyLight),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Add to Cart Button
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: TextButton(
                          onPressed: _isAddingToCart ? null : () => _showAddToCartBottomSheet(isBuyNow: false),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: _navyLight,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: _navyLight, width: 1.5),
                            ),
                          ),
                          child: _isAddingToCart 
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: _navyLight))
                              : const Text("Keranjang", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Buy Now Button
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: isOutOfStock ? null : () {
                              _checkLoginAndRun(() {
                                _showAddToCartBottomSheet(isBuyNow: true);
                              });
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: isOutOfStock ? null : const LinearGradient(colors: [_navy, Color(0xFF2980B9)]),
                                color: isOutOfStock ? Colors.grey : null,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                isOutOfStock ? "Habis" : "Beli",
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                              ),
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
        ],
      ),
    );
  }
  
  Widget _buildGlassButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }
}
