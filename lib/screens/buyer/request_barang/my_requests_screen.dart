// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../services/request_barang_service.dart';
import '../../../services/api_service.dart';
import '../checkout_screen.dart';
import '../../chat/chat_detail_screen.dart';
import 'create_request_screen.dart';

const _navy = Color(0xFF1B2838);
const _navyLight = Color(0xFF2C3E50);
const _accentOrange = Color(0xFF2980B9);
const _bgColor = Color(0xFFF0F2F5);

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  List<dynamic> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyRequests();
  }

  Future<void> _fetchMyRequests() async {
    setState(() => _isLoading = true);
    final result = await RequestBarangService.getMyRequests();
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result['success'] == true) {
          _requests = result['data'] ?? [];
        }
      });
    }
  }

  Future<void> _acceptOffer(int offerId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: _accentOrange)),
    );

    final result = await RequestBarangService.acceptOffer(offerId);
    if (mounted) Navigator.pop(context); // close dialog

    if (result['success'] == true && result['data'] != null) {
      final privateProduct = result['data'];
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tawaran diterima! Lanjut ke Checkout.')),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => CheckoutScreen(product: privateProduct),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Gagal menerima tawaran')),
        );
      }
    }
  }

  Future<void> _deleteRequest(int requestId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Request?'),
        content: const Text('Apakah Anda yakin ingin menghapus request barang ini?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      final result = await RequestBarangService.deleteRequest(requestId);
      if (result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request berhasil dihapus'), backgroundColor: Colors.green));
        }
        _fetchMyRequests();
      } else {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? 'Gagal menghapus request'), backgroundColor: Colors.red));
        }
      }
    }
  }

  String _formatRupiah(dynamic amount) {
    if (amount == null) return 'Rp0';
    return NumberFormat.currency(locale: 'id', symbol: 'Rp', decimalDigits: 0).format(double.parse(amount.toString()));
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'open': return Colors.green;
      case 'bidded': return Colors.blue;
      case 'accepted': return _accentOrange;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.transparent,
        elevation: 0,
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateRequestScreen()),
          );
          if (result == true) {
            _fetchMyRequests();
          }
        },
        label: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_navy, Color(0xFF2980B9)]),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: const Row(
              children: [
                Icon(Icons.add, color: Colors.white),
                SizedBox(width: 8),
                Text('Request Baru', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Premium Curved Header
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
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Request Barang Saya',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: _accentOrange))
                : _requests.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        color: _accentOrange,
                        onRefresh: _fetchMyRequests,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: _requests.length,
                          itemBuilder: (context, index) {
                            final req = _requests[index];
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
          Icon(Icons.assignment_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Belum Ada Request',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 8),
          Text(
            'Punya barang impian tapi belum nemu yang jual?\nBuat request sekarang!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> req) {
    final status = req['status'] ?? 'open';
    final List<dynamic> tawaranList = req['tawaran_jastips'] ?? [];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 8)),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.all(16),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(req['nama_barang'] ?? 'Barang', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: _navyLight))),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _deleteRequest(req['id']),
              ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              Text('Target: ${_formatRupiah(req['harga_target'])}', style: const TextStyle(color: _accentOrange, fontWeight: FontWeight.bold)),
              
              if (req['foto'] != null && req['foto'].toString().isNotEmpty) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(imageUrl: 
                    '${ApiService.baseUrl.replaceAll('/api', '')}/storage/${req['foto']}',
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => const SizedBox(),
                  ),
                ),
              ],
              
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(color: _getStatusColor(status), fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          children: [
            if (tawaranList.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.hourglass_empty, color: Colors.grey.shade400, size: 18),
                    const SizedBox(width: 8),
                    Text('Belum ada penawaran dari Jastiper.', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                  ],
                ),
              )
            else
              ...tawaranList.map((t) => _buildTawaranItem(t, req)),
          ],
        ),
      ),
    );
  }

  Widget _buildTawaranItem(Map<String, dynamic> tawaran, Map<String, dynamic> req) {
    final statusReq = req['status'];
    final statusTawaran = tawaran['status'];
    final jastiper = tawaran['jastiper'] ?? {};
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
        color: statusTawaran == 'accepted' ? Colors.green.shade50 : Colors.transparent,
        borderRadius: statusTawaran == 'accepted' ? const BorderRadius.vertical(bottom: Radius.circular(20)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _navyLight, width: 2),
                ),
                child: CircleAvatar(
                  backgroundColor: Colors.grey.shade200,
                  radius: 16,
                  backgroundImage: jastiper['avatar'] != null 
                    ? CachedNetworkImageProvider(
                        jastiper['avatar'].toString().startsWith('http') 
                          ? jastiper['avatar'] 
                          : "${ApiService.baseUrl.replaceAll('/api', '')}/storage/${jastiper['avatar']}"
                      ) 
                    : null,
                  child: jastiper['avatar'] == null ? Text(jastiper['name']?.substring(0, 1).toUpperCase() ?? 'J', style: const TextStyle(color: _navyLight, fontSize: 12, fontWeight: FontWeight.bold)) : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(jastiper['name'] ?? 'Jastiper', style: const TextStyle(fontWeight: FontWeight.w700, color: _navyLight)),
                    Text('Menawarkan: ${_formatRupiah(tawaran['harga_penawaran'])}', style: const TextStyle(color: _accentOrange, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          if (tawaran['catatan'] != null && tawaran['catatan'].toString().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _navyLight.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(tawaran['catatan'], style: TextStyle(fontStyle: FontStyle.italic, fontSize: 13, color: Colors.grey.shade700)),
            ),
          ],
          
          if (tawaran['gambar'] != null && tawaran['gambar'].toString().isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(imageUrl: 
                '${ApiService.baseUrl.replaceAll('/api', '')}/storage/${tawaran['gambar']}',
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => const SizedBox(),
              ),
            ),
          ],
          
          if (statusReq == 'open') ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                    label: const Text('PM Jastiper'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _navyLight,
                      side: const BorderSide(color: _navyLight, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatDetailScreen(
                            contactId: int.tryParse(jastiper['id'].toString()) ?? 0,
                            contactName: jastiper['name'] ?? 'Jastiper',
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            title: const Text('Terima Penawaran?', style: TextStyle(color: _navyLight, fontWeight: FontWeight.bold)),
                            content: const Text('Apakah Anda yakin sudah deal dengan harga dan kondisi barang ini? Anda akan diarahkan ke halaman pembayaran.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _accentOrange,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  elevation: 0,
                                ),
                                onPressed: () {
                                  Navigator.pop(context);
                                  _acceptOffer(tawaran['id']);
                                },
                                child: const Text('Ya, Deal', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ],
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
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 18),
                            SizedBox(width: 6),
                            Text('Terima Deal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ] else if (statusTawaran == 'accepted') ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 16),
                  SizedBox(width: 6),
                  Text('Tawaran ini telah diterima', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
