import 'package:flutter/material.dart';
import 'dart:math' as math;

class AnimatedWaveBackground extends StatefulWidget {
  final Widget child;
  const AnimatedWaveBackground({super.key, required this.child});

  @override
  State<AnimatedWaveBackground> createState() => _AnimatedWaveBackgroundState();
}

class _AnimatedWaveBackgroundState extends State<AnimatedWaveBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Durasi rotasi sangat lambat (15 detik)
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 15))..repeat();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Lapisan Animasi Blobs
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: BlobPainter(_controller.value),
              );
            },
          ),
        ),
        // Konten Halaman (Child)
        widget.child,
      ],
    );
  }
}

class BlobPainter extends CustomPainter {
  final double animationValue;
  BlobPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paintNavy = Paint()
      ..color = const Color(0xFF1B2838).withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    
    final paintLightBlue = Paint()
      ..color = const Color(0xFF2980B9).withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    // Pusat rotasi
    final center1 = Offset(size.width, 0); // Kanan atas
    final center2 = Offset(0, size.height); // Kiri bawah

    // Radius dengan efek breathing (memuai/menyusut)
    final double breathing1 = math.sin(animationValue * math.pi * 4) * 20;
    final double breathing2 = math.cos(animationValue * math.pi * 4) * 20;
    
    final double radius1 = 200 + breathing1;
    final double radius2 = 250 + breathing2;

    // Blob Kanan Atas (Navy)
    canvas.save();
    canvas.translate(center1.dx, center1.dy);
    canvas.rotate(animationValue * math.pi * 2); // Rotasi searah jarum jam
    // Menggambar bentuk oval tak beraturan
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: radius1 * 2, height: radius1 * 1.4), paintNavy);
    canvas.restore();

    // Blob Kiri Bawah (Biru Muda)
    canvas.save();
    canvas.translate(center2.dx, center2.dy);
    canvas.rotate(-animationValue * math.pi * 2); // Rotasi berlawanan arah
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: radius2 * 1.5, height: radius2 * 2), paintLightBlue);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BlobPainter oldDelegate) => oldDelegate.animationValue != animationValue;
}
