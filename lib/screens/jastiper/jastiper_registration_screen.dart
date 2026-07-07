import 'package:flutter/material.dart';
import 'jastiper_dashboard.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';

class JastiperRegistrationScreen extends StatefulWidget {
  const JastiperRegistrationScreen({super.key});

  @override
  State<JastiperRegistrationScreen> createState() => _JastiperRegistrationScreenState();
}

class _JastiperRegistrationScreenState extends State<JastiperRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tokoController = TextEditingController();
  final _hpController = TextEditingController();
  final _jangkauanController = TextEditingController();
  final _kotaController = TextEditingController();
  final _alamatController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final token = await DbHelper.getToken();
      if (token == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Anda harus login terlebih dahulu.')));
        }
        setState(() => _isLoading = false);
        return;
      }

      final res = await ApiService.registerJastiper(
        token: token,
        namaToko: _tokoController.text.trim(),
        noHp: _hpController.text.trim(),
        jangkauan: _jangkauanController.text.trim(),
        kotaToko: _kotaController.text.trim(),
        alamatToko: _alamatController.text.trim(),
      );

      if (mounted) {
        setState(() => _isLoading = false);
        if (res['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Pendaftaran berhasil! Akun Jastiper aktif."), backgroundColor: Color(0xFF2E7D32)),
          );
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const JastiperDashboard()));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['message'] ?? 'Gagal mendaftar.'), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  void dispose() {
    _tokoController.dispose();
    _hpController.dispose();
    _jangkauanController.dispose();
    _kotaController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Daftar Jastiper", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1B2838), Color(0xFF2980B9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.store_outlined, size: 40, color: Color(0xFF2980B9)),
                    const SizedBox(height: 12),
                    const Text("Mulai Bisnis Jastip Anda", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF2980B9))),
                    const SizedBox(height: 4),
                    Text("Lengkapi data untuk mengaktifkan fitur Penjual.", style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
                child: Column(
                  children: [
                    _field("Nama Toko / Nama Jastip", _tokoController, TextInputType.text, Icons.storefront_outlined),
                    const SizedBox(height: 12),
                    _field("Nomor HP (WhatsApp)", _hpController, TextInputType.phone, Icons.phone_android),
                    const SizedBox(height: 12),
                    _field("Jangkauan / Area Layanan", _jangkauanController, TextInputType.text, Icons.map_outlined),
                    const SizedBox(height: 12),
                    _field("Kota Toko", _kotaController, TextInputType.text, Icons.location_city_outlined),
                    const SizedBox(height: 12),
                    _field("Alamat Toko Lengkap", _alamatController, TextInputType.streetAddress, Icons.location_on_outlined),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitRegistration,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2980B9),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Kirim Pendaftaran", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller, TextInputType type, IconData icon) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade400)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade400)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2980B9), width: 1.5)),
      ),
      validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
    );
  }
}
