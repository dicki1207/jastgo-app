import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isObscureOld = true;
  bool _isObscureNew = true;
  bool _isObscureConfirm = true;
  bool _isLoading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final token = await DbHelper.getToken();
      if (token == null) throw Exception("Sesi telah habis, silakan login ulang.");

      final response = await ApiService.changePassword(
        token: token,
        oldPassword: _oldPasswordController.text,
        newPassword: _newPasswordController.text,
        newPasswordConfirmation: _confirmPasswordController.text,
      );

      if (mounted) {
        if (response['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Kata sandi berhasil diubah!"), backgroundColor: Colors.green));
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response['message'] ?? "Gagal mengubah kata sandi")));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _refresh() async {
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() {});
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required bool isObscure,
    required IconData prefixIcon,
    required VoidCallback onToggleObscure,
    required String hintText,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isObscure,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF8F9FA),
            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            prefixIcon: Icon(prefixIcon, color: const Color(0xFF7F8C8D), size: 22),
            suffixIcon: IconButton(
              icon: Icon(
                isObscure ? Icons.visibility_off : Icons.visibility,
                color: const Color(0xFFBDC3C7),
                size: 20,
              ),
              onPressed: onToggleObscure,
              splashRadius: 24,
            ),
            hintText: hintText,
            hintStyle: const TextStyle(color: Color(0xFF95A5A6), fontSize: 14, fontWeight: FontWeight.w400),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF2980B9), width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Ubah Kata Sandi",
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF1A1A2E)),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: const Color(0xFF2980B9),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField(
                  label: "Kata Sandi Lama",
                  controller: _oldPasswordController,
                  isObscure: _isObscureOld,
                  prefixIcon: Icons.lock_outline_rounded,
                  onToggleObscure: () => setState(() => _isObscureOld = !_isObscureOld),
                  hintText: "Masukkan kata sandi lama",
                  validator: (val) => val == null || val.isEmpty ? "Wajib diisi" : null,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  label: "Kata Sandi Baru",
                  controller: _newPasswordController,
                  isObscure: _isObscureNew,
                  prefixIcon: Icons.lock_reset_rounded,
                  onToggleObscure: () => setState(() => _isObscureNew = !_isObscureNew),
                  hintText: "Masukkan kata sandi baru",
                  validator: (val) => val == null || val.length < 6 ? "Minimal 6 karakter" : null,
                ),
                const SizedBox(height: 24),
                _buildTextField(
                  label: "Konfirmasi Kata Sandi Baru",
                  controller: _confirmPasswordController,
                  isObscure: _isObscureConfirm,
                  prefixIcon: Icons.check_circle_outline_rounded,
                  onToggleObscure: () => setState(() => _isObscureConfirm = !_isObscureConfirm),
                  hintText: "Ulangi kata sandi baru",
                  validator: (val) {
                    if (val == null || val.isEmpty) return "Wajib diisi";
                    if (val != _newPasswordController.text) return "Kata sandi tidak cocok";
                    return null;
                  },
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2980B9),
                      foregroundColor: Colors.white,
                      elevation: _isLoading ? 0 : 4,
                      shadowColor: const Color(0xFF2980B9).withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : const Text(
                            "Simpan Kata Sandi",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                          ),
                  ),
                ),
                const SizedBox(height: 40), // Extra bottom padding
              ],
            ),
          ),
        ),
      ),
    );
  }
}
