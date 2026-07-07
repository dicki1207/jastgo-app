import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'otp_verification_screen.dart';
import '../../widgets/animated_wave_background.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;

  void _sendReset() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        final res = await ApiService.sendOtp(_emailController.text.trim());
        if (res['success'] == true) {
          if (mounted) {
            setState(() {
              _isLoading = false;
              _emailSent = true;
            });
            // Auto navigate after 2 seconds to OTP Screen
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OtpVerificationScreen(
                      email: _emailController.text.trim(),
                      isRegister: false,
                      dummyOtp: res['otp']?.toString(),
                    ),
                  ),
                );
              }
            });
          }
        } else {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? "Gagal mengirim OTP")));
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: AnimatedWaveBackground(
        child: SafeArea(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    _emailSent ? _buildSuccessView() : _buildFormView(),
                  ],
                ),
              ),
            ),
          ),
        ),
    );
  }

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'auth_logo',
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1B2838).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.lock_reset, size: 40, color: Color(0xFF1B2838)),
            ),
          ),
          const SizedBox(height: 32),
          const Text("Lupa Kata Sandi?", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF2C3E50), letterSpacing: -1)),
          const SizedBox(height: 8),
          Text("Masukkan email yang terdaftar. Kami akan mengirimkan kode reset (OTP) untuk mengatur ulang kata sandi Anda.", style: TextStyle(fontSize: 15, color: Colors.grey.shade600, height: 1.5)),
          const SizedBox(height: 40),

          const Text("Alamat Email", style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2C3E50), fontSize: 14)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(0, 5))],
            ),
            child: TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: "nama@email.com",
                hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.normal),
                prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF2C3E50)),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF1B2838), width: 1.5)),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Email wajib diisi';
                if (!v.contains('@')) return 'Format email tidak valid';
                return null;
              },
            ),
          ),
          const SizedBox(height: 40),

          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(colors: [Color(0xFF1B2838), Color(0xFF2980B9)]),
              boxShadow: [BoxShadow(color: const Color(0xFF1B2838).withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))],
            ),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _sendReset,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: _isLoading
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                  : const Text("Kirim Kode Reset", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.mark_email_read_outlined, size: 60, color: Colors.green.shade600),
              ),
            );
          },
        ),
        const SizedBox(height: 32),
        const Text("Email Terkirim!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF2C3E50), letterSpacing: -0.5), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text("Kami telah mengirimkan kode reset (OTP) ke:\n\n${_emailController.text}", style: TextStyle(fontSize: 15, color: Colors.grey.shade600, height: 1.5), textAlign: TextAlign.center),
        const SizedBox(height: 20),
        const CircularProgressIndicator(color: Color(0xFF1B2838)),
        const SizedBox(height: 16),
        Text("Mengarahkan ke halaman verifikasi...", style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
      ],
    );
  }
}
