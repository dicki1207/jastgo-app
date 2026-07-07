import 'package:flutter/material.dart';
import '../../services/api_service.dart';

import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../services/db_helper.dart';


class JastiperEditProfileScreen extends StatefulWidget {
  const JastiperEditProfileScreen({super.key});

  @override
  State<JastiperEditProfileScreen> createState() => _JastiperEditProfileScreenState();
}

class _JastiperEditProfileScreenState extends State<JastiperEditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaTokoCtrl;
  late TextEditingController _kotaCtrl;
  late TextEditingController _alamatCtrl;
  late TextEditingController _deskripsiCtrl;
  bool _isLoading = false;
  File? _coverImage;
  String? _existingCoverUrl;

  @override
  void initState() {
    super.initState();
    _namaTokoCtrl = TextEditingController();
    _kotaCtrl = TextEditingController();
    _alamatCtrl = TextEditingController();
    _deskripsiCtrl = TextEditingController();
    _loadJastiperData();
  }

  Future<void> _loadJastiperData() async {
    final token = await DbHelper.getToken();
    if (token != null) {
      try {
        final profileRes = await ApiService.getProfile(token);
        if (profileRes['success'] == true && profileRes['data']['user'] != null && profileRes['data']['user']['jastiper'] != null) {
          final jastiper = profileRes['data']['user']['jastiper'];
          if (mounted) {
            setState(() {
              _namaTokoCtrl.text = jastiper['nama_toko'] ?? '';
              _kotaCtrl.text = jastiper['kota_toko'] ?? '';
              _alamatCtrl.text = jastiper['alamat_toko'] ?? '';
              _deskripsiCtrl.text = jastiper['deskripsi_toko'] ?? '';
              _existingCoverUrl = jastiper['foto_cover'];
            });
          }
        }
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _namaTokoCtrl.dispose();
    _kotaCtrl.dispose();
    _alamatCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCoverImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _coverImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ApiService.updateJastiperProfile(
        namaToko: _namaTokoCtrl.text,
        kotaToko: _kotaCtrl.text,
        alamat: _alamatCtrl.text,
        deskripsiToko: _deskripsiCtrl.text,
        coverImagePath: _coverImage?.path,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profil Toko Berhasil Diperbarui"), backgroundColor: Colors.green));
        Navigator.pop(context, true); // return true to refresh dashboard
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    String? hintText,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          prefixIcon: Padding(
            padding: EdgeInsets.only(bottom: maxLines > 1 ? 40 : 0),
            child: Icon(icon, color: const Color(0xFF2980B9)),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF2980B9), width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Edit Profil Toko', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1B2838), Color(0xFF2980B9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCoverPicker(),
              const SizedBox(height: 24),
              _buildTextField(
                controller: _namaTokoCtrl,
                label: "Nama Toko",
                icon: Icons.storefront_rounded,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _kotaCtrl,
                label: "Kota Toko",
                icon: Icons.location_city_rounded,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _alamatCtrl,
                label: "Alamat Lengkap",
                icon: Icons.map_rounded,
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _deskripsiCtrl,
                label: "Deskripsi (Tentang Toko)",
                hintText: "Ceritakan tentang layanan jastip Anda...",
                icon: Icons.description_rounded,
                maxLines: 5,
              ),
              const SizedBox(height: 40),
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B2838), Color(0xFF2980B9)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2980B9).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading 
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                      : const Text("Simpan Profil", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoverPicker() {
    return GestureDetector(
      onTap: _pickCoverImage,
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300, width: 2, style: BorderStyle.solid),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))
          ],
          image: _coverImage != null
              ? DecorationImage(image: FileImage(_coverImage!), fit: BoxFit.cover)
              : (_existingCoverUrl != null
                  ? DecorationImage(image: NetworkImage(_existingCoverUrl!), fit: BoxFit.cover)
                  : null),
        ),
        child: _coverImage == null && _existingCoverUrl == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_rounded, size: 40, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text("Tambah Foto Cover Toko", style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                  Text("(Opsional)", style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                ],
              )
            : Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.5)],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit, size: 14, color: Colors.white),
                          SizedBox(width: 4),
                          Text("Ubah", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
