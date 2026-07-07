import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';
import 'jastiper_edit_product_screen.dart';

class JastiperMyProductsScreen extends StatefulWidget {
  const JastiperMyProductsScreen({super.key});

  @override
  State<JastiperMyProductsScreen> createState() => _JastiperMyProductsScreenState();
}

class _JastiperMyProductsScreenState extends State<JastiperMyProductsScreen> {
  bool _isLoading = true;
  List<dynamic> _products = [];
  List<dynamic> _filteredProducts = [];
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final token = await DbHelper.getToken();
      if (token == null) throw Exception("Harap login kembali");

      final data = await ApiService.getMyProducts(token);
      setState(() {
        _products = data;
        _applySearch();
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applySearch() {
    setState(() {
      if (_searchQuery.isEmpty) {
        _filteredProducts = _products;
      } else {
        _filteredProducts = _products.where((p) {
          final title = (p['nama_barang'] ?? '').toString().toLowerCase();
          return title.contains(_searchQuery);
        }).toList();
      }
    });
  }

  Future<void> _deleteProduct(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Barang"),
        content: const Text("Apakah Anda yakin ingin menghapus barang ini secara permanen?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      final token = await DbHelper.getToken();
      if (token == null) return;
      final res = await ApiService.deleteProduct(token, id);
      if (res['success'] == true) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Barang berhasil dihapus"), backgroundColor: Colors.green));
        _fetchProducts();
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? "Gagal menghapus")));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Barang Saya", style: TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF1A1A2E)),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                _searchQuery = val.toLowerCase();
                _applySearch();
              },
              decoration: InputDecoration(
                hintText: 'Cari barang Anda...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: _searchQuery.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        _searchQuery = '';
                        _applySearch();
                        FocusScope.of(context).unfocus();
                      },
                    )
                  : null,
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF1A1A2E)))
                : RefreshIndicator(
                    onRefresh: () async {
                      await _fetchProducts();
                    },
                    color: const Color(0xFF2980B9),
                    child: _filteredProducts.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height: MediaQuery.of(context).size.height * 0.5,
                                child: const Center(child: Text("Tidak ada barang ditemukan.")),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredProducts.length,
                            itemBuilder: (context, index) {
                              final product = _filteredProducts[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 16),
                                elevation: 2,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => JastiperEditProductScreen(product: product),
                                      ),
                                    ).then((_) => _fetchProducts());
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: product['gambar'] != null
                                              ? CachedNetworkImage(imageUrl: 
                                                  product['gambar'],
                                                  width: 80,
                                                  height: 80,
                                                  fit: BoxFit.cover,
                                                  errorWidget: (context, url, error) => Container(
                                                    width: 80,
                                                    height: 80,
                                                    color: Colors.grey.shade200,
                                                    child: const Icon(Icons.broken_image, color: Colors.grey),
                                                  ),
                                                )
                                              : Container(
                                                  width: 80,
                                                  height: 80,
                                                  color: Colors.grey.shade200,
                                                  child: const Icon(Icons.image, color: Colors.grey),
                                                ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                product['nama_barang'] ?? '',
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1A2E)),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                "Rp ${_formatPrice(double.tryParse(product['harga']?.toString() ?? product['harga_jual']?.toString() ?? '0')?.toInt() ?? 0)}",
                                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFFE65100)),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                product['deskripsi'] ?? '',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                              ),
                                              const SizedBox(height: 12),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.end,
                                                children: [
                                                  OutlinedButton.icon(
                                                    onPressed: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) => JastiperEditProductScreen(product: product),
                                                        ),
                                                      ).then((_) => _fetchProducts());
                                                    },
                                                    icon: const Icon(Icons.edit, size: 16),
                                                    label: const Text("Edit"),
                                                    style: OutlinedButton.styleFrom(
                                                      foregroundColor: const Color(0xFF2C3E50),
                                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                      side: const BorderSide(color: Color(0xFF2C3E50)),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  OutlinedButton.icon(
                                                    onPressed: () => _deleteProduct(product['id']),
                                                    icon: const Icon(Icons.delete, size: 16),
                                                    label: const Text("Hapus"),
                                                    style: OutlinedButton.styleFrom(
                                                      foregroundColor: Colors.red,
                                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                      side: const BorderSide(color: Colors.red),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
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
