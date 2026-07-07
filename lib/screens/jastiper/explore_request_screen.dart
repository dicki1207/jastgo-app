// ignore_for_file: use_build_context_synchronously
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/request_barang_service.dart';
import '../../services/db_helper.dart';
import '../../services/api_service.dart';
import '../chat/chat_detail_screen.dart';

class ExploreRequestScreen extends StatefulWidget {
  const ExploreRequestScreen({super.key});

  @override
  State<ExploreRequestScreen> createState() => _ExploreRequestScreenState();
}

class _ExploreRequestScreenState extends State<ExploreRequestScreen> {
  List<dynamic> _requests = [];
  List<dynamic> _filteredRequests = [];
  String _searchQuery = "";
  bool _isLoading = true;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final token = await DbHelper.getToken();
    if (token == null) return;
    
    final res = await ApiService.getProfile(token);
    if (mounted && res['success'] == true && res['data'] != null) {
      setState(() => _currentUserId = res['data']['id']);
    }
  }

  Future<void> _fetchRequests() async {
    setState(() => _isLoading = true);
    final result = await RequestBarangService.getOpenRequests();
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result['success'] == true) {
          _requests = result['data'] ?? [];
          _applyFilter();
        }
      });
    }
  }

  void _applyFilter() {
    setState(() {
      _filteredRequests = _requests.where((req) {
        final name = (req['nama_barang'] ?? '').toString().toLowerCase();
        final asal = (req['lokasi_asal'] ?? '').toString().toLowerCase();
        final tujuan = (req['lokasi_tujuan'] ?? '').toString().toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || asal.contains(query) || tujuan.contains(query);
      }).toList();
    });
  }

  void _showMakeOfferDialog(Map<String, dynamic> req) {
    final hargaController = TextEditingController();
    final catatanController = TextEditingController();
    File? selectedImage;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Berikan Penawaran', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: hargaController,
                    decoration: InputDecoration(
                      labelText: 'Harga Penawaran Rp',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: catatanController,
                    decoration: InputDecoration(
                      labelText: 'Catatan (Cth: Bisa dicarikan besok, ada ongkos admin)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.image),
                    label: const Text('Unggah Gambar Barang (Opsional)'),
                    onPressed: () async {
                      final picker = ImagePicker();
                      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                      if (pickedFile != null) {
                        setModalState(() => selectedImage = File(pickedFile.path));
                      }
                    },
                  ),
                  if (selectedImage != null) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(selectedImage!, height: 100, width: double.infinity, fit: BoxFit.cover),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2980B9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              if (hargaController.text.isEmpty) return;
                              setModalState(() => isSubmitting = true);
                              
                              final res = await RequestBarangService.makeOffer(
                                requestId: req['id'],
                                hargaPenawaran: hargaController.text,
                                catatan: catatanController.text,
                                gambarPath: selectedImage?.path,
                              );
                              
                              setModalState(() => isSubmitting = false);
                              if (mounted) {
                                Navigator.pop(context); // close bottomsheet
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(res['message'] ?? 'Berhasil mengajukan penawaran')),
                                );
                                if (res['success'] == true) {
                                  _fetchRequests(); // refresh
                                }
                              }
                            },
                      child: isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Kirim Penawaran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatRupiah(dynamic amount) {
    if (amount == null) return 'Rp0';
    return NumberFormat.currency(locale: 'id', symbol: 'Rp', decimalDigits: 0).format(double.parse(amount.toString()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Column(
        children: [
          // Navy Curved Header with Search Bar
          Container(
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, left: 20, right: 20, bottom: 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1B2838), Color(0xFF2980B9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 16),
                    const Text('Papan Request', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: TextField(
                    onChanged: (val) {
                      _searchQuery = val;
                      _applyFilter();
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari nama barang, lokasi...',
                      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF2980B9)),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF2980B9)))
                : _filteredRequests.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        color: const Color(0xFF2980B9),
                        onRefresh: _fetchRequests,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredRequests.length,
                          itemBuilder: (context, index) {
                            final req = _filteredRequests[index];
                            return _buildRequestCard(req);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Papan Request Kosong',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada pembeli yang mencari barang saat ini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> req) {
    final user = req['user'] ?? {};
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF2C3E50),
                  radius: 16,
                  child: Text(user['name']?.substring(0, 1).toUpperCase() ?? 'U', style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(user['name'] ?? 'Pembeli', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                Text(
                  DateFormat('dd MMM').format(DateTime.parse(req['created_at'])),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(req['nama_barang'] ?? 'Barang', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            if (req['foto'] != null && req['foto'].toString().isNotEmpty) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(imageUrl: 
                  '${ApiService.baseUrl.replaceAll('/api', '')}/storage/${req['foto']}',
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) => const SizedBox(),
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (req['deskripsi'] != null) ...[
              Text(req['deskripsi'], style: TextStyle(color: Colors.grey[700])),
              const SizedBox(height: 8),
            ],
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Harga Target', style: TextStyle(color: Colors.grey)),
                      Text(_formatRupiah(req['harga_target']), style: const TextStyle(color: Color(0xFF2980B9), fontWeight: FontWeight.bold)),
                    ],
                  ),
                  if (req['lokasi_asal'] != null || req['lokasi_tujuan'] != null) ...[
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Rute', style: TextStyle(color: Colors.grey)),
                        Text('${req['lokasi_asal'] ?? 'Bebas'} ➔ ${req['lokasi_tujuan'] ?? 'Bebas'}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (user['id'] != _currentUserId)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.chat_bubble_outline, size: 18),
                      label: const Text('PM Pembeli'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2C3E50),
                        side: const BorderSide(color: Color(0xFF2C3E50)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatDetailScreen(
                              contactId: int.tryParse(user['id'].toString()) ?? 0,
                              contactName: user['name'] ?? 'Pembeli',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2980B9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => _showMakeOfferDialog(req),
                      child: const Text('Ajukan Tawaran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            if (user['id'] == _currentUserId)
              const Center(
                child: Text('Ini adalah request buatan Anda sendiri.', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
              ),
          ],
        ),
      ),
    );
  }
}
