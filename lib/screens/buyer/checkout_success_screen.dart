import 'package:flutter/material.dart';

class CheckoutSuccessScreen extends StatefulWidget {
  const CheckoutSuccessScreen({super.key});

  @override
  State<CheckoutSuccessScreen> createState() => _CheckoutSuccessScreenState();
}

class _CheckoutSuccessScreenState extends State<CheckoutSuccessScreen> with TickerProviderStateMixin {
  late AnimationController _checkController;
  late AnimationController _confettiController;
  late Animation<double> _checkScale;
  late Animation<double> _checkFade;
  late List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _checkScale = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _checkController, curve: Curves.elasticOut));
    _checkFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _checkController, curve: Curves.easeIn));

    _confettiController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000));

    // Generate confetti particles
    _particles = List.generate(30, (i) {
      return _ConfettiParticle(
        color: [
          const Color(0xFFE74C3C), const Color(0xFF2C3E50), const Color(0xFF27AE60),
          const Color(0xFFF39C12), const Color(0xFF3498DB), const Color(0xFF9B59B6),
        ][i % 6],
        startX: (i * 37 % 400).toDouble() - 50,
        startY: -20.0 - (i * 13 % 100),
        endY: 800.0 + (i * 17 % 200),
        rotation: (i * 47 % 360).toDouble(),
        size: 6.0 + (i % 4) * 2,
      );
    });

    Future.delayed(const Duration(milliseconds: 200), () {
      _checkController.forward();
      _confettiController.forward();
    });
  }

  @override
  void dispose() {
    _checkController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Confetti
          AnimatedBuilder(
            animation: _confettiController,
            builder: (context, child) {
              return CustomPaint(
                size: Size(MediaQuery.of(context).size.width, MediaQuery.of(context).size.height),
                painter: _ConfettiPainter(particles: _particles, progress: _confettiController.value),
              );
            },
          ),

          // Main content
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated check
                    FadeTransition(
                      opacity: _checkFade,
                      child: ScaleTransition(
                        scale: _checkScale,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFF27AE60).withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF27AE60).withValues(alpha: 0.3), width: 3),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(color: Color(0xFF27AE60), shape: BoxShape.circle),
                            child: const Icon(Icons.check, size: 48, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Text
                    FadeTransition(
                      opacity: _checkFade,
                      child: Column(children: [
                        const Text("Yeay! 🎉", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF2C3E50))),
                        const SizedBox(height: 8),
                        const Text("Pre-Order Berhasil!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
                        const SizedBox(height: 12),
                        Text("Pesanan Anda sedang diproses oleh Jastiper.\nKami akan mengirimkan notifikasi setiap ada update.", textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.grey.shade500, height: 1.5)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                          child: const Text("No. Resi: JSTG-99830012", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 40),

                    // Buttons
                    SizedBox(
                      width: double.infinity, height: 48,
                      child: ElevatedButton(
                        onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2C3E50), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        child: const Text("Kembali ke Beranda", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity, height: 48,
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF2C3E50), side: BorderSide(color: Colors.grey.shade300), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        child: const Text("Lacak Pesanan", style: TextStyle(fontSize: 14)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiParticle {
  final Color color;
  final double startX, startY, endY, rotation, size;
  const _ConfettiParticle({required this.color, required this.startX, required this.startY, required this.endY, required this.rotation, required this.size});
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;
  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final paint = Paint()..color = p.color.withValues(alpha: (1 - progress).clamp(0.0, 1.0));
      final x = p.startX + (progress * 60 * (particles.indexOf(p) % 2 == 0 ? 1 : -1));
      final y = p.startY + progress * (p.endY - p.startY);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * p.rotation * 0.05);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => oldDelegate.progress != progress;
}
