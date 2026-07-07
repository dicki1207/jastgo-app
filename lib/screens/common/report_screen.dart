import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';

class ReportScreen extends StatefulWidget {
  final String targetName; 
  final int targetUserId;

  const ReportScreen({super.key, required this.targetName, required this.targetUserId});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _keteranganController = TextEditingController();
  String? _selectedKategori;
  bool _isLoading = false;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  final List<String> _kategoriLaporan = [
    'Terindikasi Penipuan / Fiktif',
    'Menjual Barang Ilegal / Terlarang',
    'Meminta Transaksi di Luar Aplikasi',
    'Harga Sangat Tidak Wajar',
    'Pelayanan Sangat Buruk / Kasar',
    'Lainnya'
  ];

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      setState(() => _imageFile = File(image.path));
    }
  }

  void _submitLaporan() async {
    if (_formKey.currentState!.validate()) {
      if (_imageFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Anda wajib melampirkan bukti foto/screenshot!'), backgroundColor: Colors.red));
        return;
      }

      setState(() => _isLoading = true);

      try {
        final token = await DbHelper.getToken();
        if (token == null) throw Exception("Harap login terlebih dahulu.");

        String alasanPenuh = "Kategori: $_selectedKategori\nDetail: ${_keteranganController.text}";

        final response = await ApiService.submitLaporan(
          token: token,
          terlaporId: widget.targetUserId,
          alasan: alasanPenuh,
          buktiFotoPath: _imageFile!.path,
        );

        setState(() => _isLoading = false);

        if (response['success'] == true) {

      if (mounted) {
        // Tampilkan dialog sukses
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
                  child: Icon(Icons.check_circle, color: Colors.green.shade600, size: 48),
                ),
                const SizedBox(height: 24),
                const Text("Laporan Diterima", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                const SizedBox(height: 12),
                const Text(
                  "Terima kasih atas laporan Anda. Tim kami akan segera meninjau bukti-bukti yang diberikan dan menindaklanjutinya.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2C3E50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      Navigator.pop(context); // Tutup dialog
                      Navigator.pop(context); // Kembali ke halaman sebelumnya
                    },
                    child: const Text("Tutup", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response['message'] ?? 'Gagal mengirim laporan'), backgroundColor: Colors.red));
          }
        }
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e'), backgroundColor: Colors.red));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text("Laporkan Pengguna", style: TextStyle(color: Color(0xFF2C3E50), fontSize: 16, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF2C3E50), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Target
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.shade100),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.report_problem_rounded, color: Colors.red.shade400, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Melaporkan:", style: TextStyle(fontSize: 12, color: Colors.red.shade800)),
                            const SizedBox(height: 4),
                            Text(widget.targetName, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red.shade900)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Kategori
                const Text("Kategori Masalah", style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2C3E50), fontSize: 14)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedKategori,
                  isExpanded: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2C3E50))),
                  ),
                  hint: const Text("Pilih jenis pelanggaran"),
                  items: _kategoriLaporan.map((kategori) {
                    return DropdownMenuItem(value: kategori, child: Text(kategori));
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedKategori = val),
                  validator: (val) => val == null ? 'Pilih kategori masalah' : null,
                ),
                const SizedBox(height: 24),

                // Detail Kronologi
                const Text("Kronologi / Penjelasan Tambahan", style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2C3E50), fontSize: 14)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _keteranganController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: "Ceritakan secara detail apa yang terjadi. Hal ini sangat membantu tim kami dalam menginvestigasi laporan Anda.",
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13, height: 1.5),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.all(16),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2C3E50))),
                  ),
                  validator: (v) => v == null || v.trim().length < 10 ? 'Mohon jelaskan minimal 10 karakter' : null,
                ),
                const SizedBox(height: 24),

                // Unggah Bukti
                Row(
                  children: [
                    const Expanded(
                      child: Text("Lampirkan Bukti Foto/Screenshot", style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2C3E50), fontSize: 14)),
                    ),
                    const SizedBox(width: 8),
                    Text("(Wajib)", style: TextStyle(fontSize: 12, color: Colors.red.shade400, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _imageFile != null ? Colors.green : Colors.grey.shade300, style: BorderStyle.solid, width: 1.5),
                    ),
                    child: _imageFile != null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image, size: 32, color: Colors.green.shade500),
                              const SizedBox(height: 8),
                              Text("1 file terlampir", style: TextStyle(color: Colors.green.shade600, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              const Text("Ketuk untuk mengubah", style: TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined, size: 32, color: Colors.grey.shade400),
                              const SizedBox(height: 8),
                              Text("Ketuk untuk unggah gambar", style: TextStyle(color: Colors.grey.shade500)),
                              const SizedBox(height: 4),
                              Text("Maks 5MB", style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                            ],
                          ),
                  ),
                ),
                if (_imageFile == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 4),
                    child: Text("Bukti berupa chat/screenshot wajib diunggah.", style: TextStyle(color: Colors.red.shade400, fontSize: 12)),
                  ),
                const SizedBox(height: 40),

                // Tombol Kirim
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : _submitLaporan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isLoading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("Kirim Laporan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Dengan mengirimkan laporan ini, Anda menyatakan bahwa informasi yang diberikan adalah benar dan dapat dipertanggungjawabkan.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12, height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
