import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/api_service.dart';

class JastiperUpdateStatus extends StatefulWidget {
  final int pesananId;
  final String currentStatus;
  final String? noResi;
  final String? alamatPengiriman;
  final String? catatan;
  final List<dynamic>? items;

  const JastiperUpdateStatus({
    super.key,
    required this.pesananId,
    required this.currentStatus,
    this.noResi,
    this.alamatPengiriman,
    this.catatan,
    this.items,
  });

  @override
  State<JastiperUpdateStatus> createState() => _JastiperUpdateStatusState();
}

class _JastiperUpdateStatusState extends State<JastiperUpdateStatus> {
  late String _selectedStatus;
  String? _selectedKurir;
  final TextEditingController _resiController = TextEditingController();
  bool _isLoading = false;

  late List<String> _statusList;

  final List<String> _kurirList = [
    "JNE",
    "JNT",
    "Sicepat",
    "Anteraja",
    "Pos",
    "Gojek (Instan)",
    "Grab (Instan)",
    "Maxim (Instan)"
  ];

  @override
  void initState() {
    super.initState();
    _statusList = [
      "DIKIRIM",
      "DIBATALKAN"
    ];
    _selectedStatus = widget.currentStatus;
    if (!_statusList.contains(_selectedStatus)) {
      _statusList.insert(0, _selectedStatus);
    }
    if (widget.noResi != null) {
      _resiController.text = widget.noResi!;
    }
  }

  Future<void> _updateStatus() async {
    setState(() => _isLoading = true);
    try {
      String? finalResi = _resiController.text.trim();
      if (_selectedStatus == 'DIKIRIM' && finalResi.isEmpty) {
        finalResi = "JSTG-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}";
      }
      
      final res = await ApiService.updateJastiperOrderStatus(
        pesananId: widget.pesananId,
        status: _selectedStatus,
        noResi: _selectedStatus == 'DIKIRIM' ? finalResi : null,
        jasaPengiriman: _selectedStatus == 'DIKIRIM' ? (_selectedKurir ?? "Kurir Pribadi") : null,
      );
      if (!mounted) return;
      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Status berhasil diupdate!"), backgroundColor: Color(0xFF2E7D32)),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Gagal mengupdate')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi kesalahan: $e")),
      );
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Update Status", style: TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF1A1A2E)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info pesanan
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Pesanan ID #${widget.pesananId}", style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 12),
                  const Text("Informasi Pengiriman", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text("Alamat Pengiriman:", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(widget.alamatPengiriman ?? 'Belum ada alamat', style: const TextStyle(fontSize: 13, color: Colors.black87)),
                  const SizedBox(height: 12),
                  const Text("Catatan untuk Penjual:", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text((widget.catatan == null || widget.catatan!.isEmpty) ? '-' : widget.catatan!, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                  if (widget.items != null && widget.items!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Divider(color: Color(0xFFEEEEEE), thickness: 1),
                    const SizedBox(height: 8),
                    const Text("Detail Pesanan", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...widget.items!.map((item) {
                      final barang = item['barang'] ?? {};
                      final gambar = barang['gambar'];
                      final varian = item['varian'];
                      final qty = item['jumlah'] ?? 1;
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                                image: gambar != null && gambar != ''
                                    ? DecorationImage(
                                        image: CachedNetworkImageProvider(
                                          gambar.toString().startsWith('http')
                                              ? gambar
                                              : '${ApiService.baseUrl.replaceAll('/api', '/storage/')}$gambar'
                                        ),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: gambar == null || gambar == ''
                                  ? const Icon(Icons.shopping_bag_outlined, color: Colors.grey)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    barang['nama_barang'] ?? 'Unknown Product',
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  if (varian != null)
                                    Text(
                                      "Varian: $varian",
                                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: 11, color: Colors.grey.shade600),
                                    ),
                                  Text(
                                    "Jumlah: $qty",
                                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 11, color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Dropdown
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Pilih Status Baru", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedStatus,
                        isExpanded: true,
                        items: _statusList.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(status.replaceAll('_', ' '), style: const TextStyle(fontSize: 13)),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedStatus = val!),
                      ),
                    ),
                  ),
                  if (_selectedStatus == 'DIKIRIM') ...[
                    const SizedBox(height: 16),
                    const Text("Kurir Pengiriman", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          hint: const Text("Pilih Kurir", style: TextStyle(fontSize: 13)),
                          value: _selectedKurir,
                          isExpanded: true,
                          items: _kurirList.map((val) => DropdownMenuItem(value: val, child: Text(val, style: const TextStyle(fontSize: 13)))).toList(),
                          onChanged: (val) => setState(() => _selectedKurir = val),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(_selectedKurir != null && _selectedKurir!.contains('Instan') ? "Nama Driver (Bisa dikosongkan)" : "Nomor Resi (Bisa dikosongkan)", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _resiController,
                      decoration: InputDecoration(
                        hintText: _selectedKurir != null && _selectedKurir!.contains('Instan') ? "Masukkan nama driver (mis. Budi Gojek)" : "Kosongkan untuk resi otomatis",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ]
                ],
              ),
            ),


            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _updateStatus,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A1A2E),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: _isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text("Simpan & Beritahu Pembeli", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
