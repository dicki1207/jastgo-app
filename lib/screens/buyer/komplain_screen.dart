import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';
import 'package:fluttertoast/fluttertoast.dart';

class KomplainScreen extends StatefulWidget {
  final int pesananId;
  final String invoiceNumber;

  const KomplainScreen({
    super.key,
    required this.pesananId,
    required this.invoiceNumber,
  });

  @override
  State<KomplainScreen> createState() => _KomplainScreenState();
}

class _KomplainScreenState extends State<KomplainScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _penjelasanController = TextEditingController();
  String? _selectedAlasan;
  final List<File> _imageFiles = [];
  bool _isLoading = false;

  String? _selectedJenisKomplain = 'RUSAK';
  final List<String> _alasanOptions = [
    'Barang Rusak / Cacat',
    'Barang Hilang dalam Pengiriman',
    'Tidak Sesuai Deskripsi / Foto',
    'Jumlah Barang Kurang',
    'Lainnya'
  ];

  Future<void> _pickImage() async {
    final pickedFiles = await ImagePicker().pickMultiImage(imageQuality: 70);
    if (pickedFiles.isNotEmpty) {
      if (_imageFiles.length + pickedFiles.length > 3) {
        Fluttertoast.showToast(msg: "Maksimal 3 foto yang bisa diunggah");
        return;
      }
      setState(() {
        _imageFiles.addAll(pickedFiles.map((e) => File(e.path)));
      });
    }
  }

  Future<void> _submitKomplain() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedJenisKomplain == null) {
      Fluttertoast.showToast(msg: "Pilih jenis komplain terlebih dahulu");
      return;
    }
    if (_selectedAlasan == null) {
      Fluttertoast.showToast(msg: "Pilih alasan komplain terlebih dahulu");
      return;
    }
    if (_imageFiles.isEmpty) {
      Fluttertoast.showToast(msg: "Anda harus mengunggah minimal 1 foto bukti");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final token = await DbHelper.getToken();
      if (token == null) throw Exception("Sesi Anda telah berakhir, silakan login ulang.");

      final res = await ApiService.ajukanKomplain(
        token: token,
        pesananId: widget.pesananId,
        jenisKomplain: _selectedJenisKomplain!,
        alasan: _selectedAlasan!,
        penjelasan: _penjelasanController.text.trim(),
        imagePaths: _imageFiles.map((e) => e.path).toList(),
      );

      if (res['success'] == true) {
        Fluttertoast.showToast(msg: res['message'] ?? 'Komplain berhasil diajukan');
        if (mounted) {
          Navigator.pop(context, true); // Return true to refresh previous screen
        }
      } else {
        Fluttertoast.showToast(msg: res['message'] ?? 'Gagal mengajukan komplain');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Ajukan Komplain", style: TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF1A1A2E)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFFEEBA)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Color(0xFF856404), size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Uang Anda aman bersama kami. Jelaskan masalah pesanan #${widget.invoiceNumber} dan admin kami akan segera membantu Anda.",
                        style: const TextStyle(color: Color(0xFF856404), fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text("Pilih Solusi / Tindakan", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    RadioListTile<String>(
                      title: const Text("Pengembalian Barang & Dana", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      subtitle: const Text("Pilih ini jika barang rusak/cacat dan harus dikirim balik ke Jastiper", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      value: 'RUSAK',
                      groupValue: _selectedJenisKomplain,
                      activeColor: const Color(0xFF1A1A2E),
                      onChanged: (val) => setState(() => _selectedJenisKomplain = val),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Text("Pengembalian Dana Saja", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      subtitle: const Text("Pilih ini jika paket hilang dalam pengiriman dan barang tidak sampai", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      value: 'HILANG',
                      groupValue: _selectedJenisKomplain,
                      activeColor: const Color(0xFF1A1A2E),
                      onChanged: (val) => setState(() => _selectedJenisKomplain = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text("Pilih Alasan Detail", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF1A1A2E))),
                ),
                hint: const Text("Pilih Alasan"),
                initialValue: _selectedAlasan,
                items: _alasanOptions.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() => _selectedAlasan = newValue);
                },
                validator: (value) => value == null ? 'Pilih alasan komplain' : null,
              ),
              const SizedBox(height: 20),

              const Text("Penjelasan Detail", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _penjelasanController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: "Jelaskan secara rinci kerusakan atau masalah yang terjadi pada barang ini...",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF1A1A2E))),
                ),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Penjelasan tidak boleh kosong' : null,
              ),
              const SizedBox(height: 20),

              const Text("Foto Bukti (Wajib)", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ..._imageFiles.asMap().entries.map((entry) {
                    int idx = entry.key;
                    File file = entry.value;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(image: FileImage(file), fit: BoxFit.cover),
                          ),
                        ),
                        Positioned(
                          top: -10,
                          right: -10,
                          child: IconButton(
                            icon: const Icon(Icons.remove_circle, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                _imageFiles.removeAt(idx);
                              });
                            },
                          ),
                        ),
                      ],
                    );
                  }),
                  if (_imageFiles.length < 3)
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt_outlined, size: 30, color: Colors.grey.shade400),
                            const SizedBox(height: 4),
                            Text("${_imageFiles.length}/3 Foto", style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitKomplain,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626), // Merah komplain
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: _isLoading
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Kirim Komplain & Tahan Dana", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 12),
              const Text("Uang pesanan tidak akan diteruskan ke Jastiper hingga masalah ini diselesaikan oleh Admin.", 
                style: TextStyle(fontSize: 12, color: Colors.grey), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
