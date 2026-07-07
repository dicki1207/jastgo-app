import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import '../buyer/komplain_screen.dart' as buyer_komplain;
import '../buyer/tracker_screen.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';

class OrderDetailScreen extends StatelessWidget {
  final String resi;
  final String itemName;
  final String status;
  final String? rawStatus;
  final String method;
  final int paidAmount;
  final int orderId;
  final String invoiceNumber;
  final String? imageUrl;
  final dynamic komplain;
  final String? alamatPengiriman;
  final String? catatan;
  final String? paymentMethod;
  final int baseAmount;
  final int adminFee;

  const OrderDetailScreen({
    super.key,
    required this.resi,
    required this.itemName,
    required this.status,
    this.rawStatus,
    required this.method,
    required this.paidAmount,
    required this.orderId,
    required this.invoiceNumber,
    this.imageUrl,
    this.komplain,
    this.alamatPengiriman,
    this.catatan,
    this.paymentMethod,
    this.baseAmount = 0,
    this.adminFee = 0,
  });

  @override
  Widget build(BuildContext context) {
    Color sc = status == "Pesanan Selesai" ? const Color(0xFF27AE60) : status == "Tiba di Indonesia" ? const Color(0xFFE74C3C) : const Color(0xFF2980B9);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Detail Pesanan", style: TextStyle(color: Color(0xFF1B2838), fontWeight: FontWeight.w800, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF1B2838)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.shade200, height: 1.0),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: sc.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: sc.withValues(alpha: 0.3))),
              child: Row(
                children: [
                  Icon(Icons.local_shipping_outlined, color: sc),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Status Saat Ini", style: TextStyle(fontSize: 12, color: sc.withValues(alpha: 0.8))),
                        Text(status.replaceAll('_', ' '), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: sc)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Item Details
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("ID Pesanan", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(resi, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 70, height: 70,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100, 
                          borderRadius: BorderRadius.circular(12),
                          image: imageUrl != null && imageUrl!.isNotEmpty
                              ? DecorationImage(
                                  image: CachedNetworkImageProvider(imageUrl!.startsWith('http') ? imageUrl! : "${ApiService.baseUrl.replaceAll('/api', '')}/storage/$imageUrl"),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: imageUrl == null || imageUrl!.isEmpty
                            ? const Icon(Icons.shopping_bag_outlined, color: Colors.grey, size: 30)
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(itemName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF1B2838)), maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2980B9).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text("1x Barang", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF2980B9))),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Detail Tambahan (Alamat, Catatan)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Informasi Pengiriman", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text("Alamat Pengiriman", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(alamatPengiriman ?? 'Belum ada alamat', style: const TextStyle(fontSize: 14, color: Colors.black87)),
                  const SizedBox(height: 16),
                  const Text("Catatan untuk Penjual", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text((catatan == null || catatan!.isEmpty) ? '-' : catatan!, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Deskripsi Transaksi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Rincian Pembayaran", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _buildPaymentRow("Metode Pembayaran", paymentMethod ?? method),
                  const SizedBox(height: 8),
                  _buildPaymentRow("Total Harga Barang", "Rp $baseAmount"),
                  const SizedBox(height: 8),
                  _buildPaymentRow("Biaya Admin", "Rp $adminFee"),
                  const SizedBox(height: 8),
                  _buildPaymentRow("Total Dibayar", "Rp $paidAmount", isBold: true, color: const Color(0xFF2C3E50)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tindakan
            if ((rawStatus ?? status).toUpperCase() == 'MENUNGGU_PEMBAYARAN') ...[
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () async {
                    bool? confirm = await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Batalkan Pesanan?"),
                        content: const Text("Apakah Anda yakin ingin membatalkan pesanan ini?"),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Tutup")),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                            child: const Text("Ya, Batalkan", style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      if (!context.mounted) return;
                      try {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Membatalkan pesanan...")));
                        final token = await DbHelper.getToken();
                        if (token == null) throw Exception("Sesi kadaluarsa");
                        
                        final res = await ApiService.cancelPesanan(token, orderId);
                        if (res['success'] == true) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pesanan dibatalkan", style: TextStyle(color: Colors.white)), backgroundColor: Colors.green));
                            Navigator.pop(context, true);
                          }
                        } else {
                          throw Exception(res['message'] ?? 'Gagal membatalkan');
                        }
                      } catch (e) {
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
                      }
                    }
                  },
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: const Text("Batalkan Pesanan", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
            ],
            
            if (resi.isNotEmpty && resi != '-' && !['SELESAI', 'DIBATALKAN', 'DIBATALKAN_REFUND', 'BATAL_SISTEM', 'KOMPLAIN'].contains((rawStatus ?? status).toUpperCase())) ...[
              const SizedBox(height: 12),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF1B2838), Color(0xFF2C3E50)]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: const Color(0xFF1B2838).withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TrackerScreen(initialResi: resi, pesananId: orderId),
                      ),
                    );
                  },
                  icon: const Icon(Icons.location_on_rounded, color: Colors.white, size: 20),
                  label: const Text("Lacak Pengiriman", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
            
            if ((rawStatus ?? status).toUpperCase() == 'SELESAI') ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Color(0xFF4CAF50), size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Status Pengiriman", style: TextStyle(fontSize: 12, color: Color(0xFF2E7D32))),
                          const SizedBox(height: 4),
                          const Text("Delivered (Paket Telah Diterima)", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Tombol Pesanan Diterima jika status DIKIRIM
            if ((rawStatus ?? status).toUpperCase() == 'DIKIRIM') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    // Konfirmasi
                    // Dialog dengan StatefulBuilder untuk menampung gambar
                    File? pickedImage;
                    bool? confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return StatefulBuilder(
                          builder: (context, setState) {
                            return AlertDialog(
                              title: const Text("Pesanan Diterima?"),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text("Silakan unggah foto bukti terima barang. Dana akan diteruskan ke Jastiper setelah ini."),
                                  const SizedBox(height: 16),
                                  InkWell(
                                    onTap: () async {
                                      final picker = ImagePicker();
                                      final pickedFile = await picker.pickImage(source: ImageSource.camera);
                                      if (pickedFile != null) {
                                        setState(() => pickedImage = File(pickedFile.path));
                                      }
                                    },
                                    child: Container(
                                      height: 150,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: Colors.grey.shade400, style: BorderStyle.solid),
                                      ),
                                      child: pickedImage != null
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(10),
                                              child: Image.file(pickedImage!, fit: BoxFit.cover),
                                            )
                                          : const Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                                                SizedBox(height: 8),
                                                Text("Ambil Foto Bukti", style: TextStyle(color: Colors.grey)),
                                              ],
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
                                ElevatedButton(
                                  onPressed: pickedImage == null ? null : () => Navigator.pop(context, true),
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2980B9)),
                                  child: const Text("Kirim & Selesai"),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    );

                    if (confirm == true && pickedImage != null) {
                      if (!context.mounted) return;
                      try {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mengunggah bukti & menyelesaikan pesanan...")));
                        final res = await ApiService.terimaPesanan(orderId, fotoBukti: pickedImage);
                        if (res['success'] == true) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Hore! Pesanan selesai.")));
                            Navigator.pop(context, true); // kembali ke halaman sebelumnya dengan flag refresh
                          }
                        } else {
                          throw Exception(res['message'] ?? 'Gagal menyelesaikan pesanan');
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                        }
                      }
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                  label: const Text("Barang Sudah Diterima", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2980B9), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ),
            ],
            
            // Tombol Komplain jika status DIKIRIM
            if ((rawStatus ?? status).toUpperCase() == 'DIKIRIM') ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () async {
                    final invoiceStr = invoiceNumber.replaceAll('#', '');
                    final res = await Navigator.push(context, MaterialPageRoute(
                      builder: (context) => buyer_komplain.KomplainScreen(
                        pesananId: orderId, // We need orderId
                        invoiceNumber: invoiceStr,
                      ),
                    ));
                    if (res == true) {
                      if (!context.mounted) return;
                      // refresh handled outside or just pop
                      Navigator.pop(context, true);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                  ),
                  child: const Text("Barang Bermasalah? Ajukan Komplain", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
            
            // Jika sudah dikomplain
            if ((rawStatus ?? status).toUpperCase() == 'KOMPLAIN') ...[
              const SizedBox(height: 16),
              
              if (komplain != null && komplain['status'] == 'MENUNGGU_RETUR') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: Color(0xFFE65100)),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text("Komplain Disetujui. Anda harus mengirimkan barang retur ke Jastiper agar dana bisa dikembalikan.", style: TextStyle(color: Color(0xFFE65100), fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () async {
                            final token = await DbHelper.getToken();
                            if (token == null) return;
                            
                            // Show loading
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Memproses resi retur...")));
                            
                            final res = await ApiService.kirimRetur(token, komplain['id']);
                            if (res['success'] == true) {
                              // ignore: use_build_context_synchronously
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Resi berhasil di-generate!")));
                              // ignore: use_build_context_synchronously
                              Navigator.pop(context, true);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE65100),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
                          ),
                          child: const Text("Kirim Barang Retur", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        ),
                      )
                    ],
                  ),
                )
              ] else if (komplain != null && komplain['status'] == 'RETUR_DIKIRIM') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF90CAF9))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.local_shipping, color: Color(0xFF1565C0)),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text("Barang Retur Sedang Dikirim", style: TextStyle(color: Color(0xFF1565C0), fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text("Silakan tempel nomor resi ini di paket retur Anda:", style: TextStyle(fontSize: 12, color: Colors.black87)),
                      const SizedBox(height: 4),
                      Text(komplain['resi_retur'] ?? '-', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
                      const SizedBox(height: 4),
                      const Text("Menunggu Jastiper mengkonfirmasi penerimaan retur.", style: TextStyle(fontSize: 12, color: Colors.black54)),
                    ],
                  ),
                )
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Color(0xFFDC2626)),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text("Pesanan sedang dalam proses peninjauan sengketa (Komplain) oleh Admin JastGo.", style: TextStyle(color: Color(0xFFDC2626), fontSize: 13)),
                      ),
                    ],
                  ),
                )
              ]
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentRow(String label, String value, {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color ?? Colors.black87)),
      ],
    );
  }
}


