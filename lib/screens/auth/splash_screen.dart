import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'onboarding_screen.dart';
import '../common/main_navigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _planeController;
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _planeFade;
  late Animation<Offset> _planeSlide;

  @override
  void initState() {
    super.initState();

    // Logo animation
    _logoController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(CurvedAnimation(parent: _logoController, curve: Curves.elasticOut));
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeIn));

    // Text animation
    _textController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));

    // Plane animation
    _planeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _planeFade = Tween<double>(begin: 0.0, end: 0.3).animate(CurvedAnimation(parent: _planeController, curve: Curves.easeIn));
    _planeSlide = Tween<Offset>(begin: const Offset(-1.5, 0.5), end: const Offset(1.5, -0.5)).animate(CurvedAnimation(parent: _planeController, curve: Curves.easeInOut));

    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    _textController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _planeController.forward();
    await Future.delayed(const Duration(milliseconds: 1800));
    if (mounted) {
      _navigateNext();
    }
  }

  void _navigateNext() async {
    // Cek apakah sudah login (ada token)
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

    if (!mounted) return;

    Widget destination;
    if (token != null && token.isNotEmpty) {
      // Sudah login → langsung ke home
      destination = const MainNavigation();
    } else if (hasSeenOnboarding) {
      // Sudah pernah lihat onboarding → langsung ke home
      destination = const MainNavigation();
    } else {
      // Pertama kali install → onboarding
      destination = const OnboardingScreen();
    }

    Navigator.pushReplacement(context, PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => destination,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 500),
    ));
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _planeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2C3E50), Color(0xFF34495E), Color(0xFF2C3E50)],
          ),
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(top: -80, right: -80, child: Container(width: 200, height: 200, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.03)))),
            Positioned(bottom: -120, left: -60, child: Container(width: 280, height: 280, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.03)))),

            // Flying plane
            AnimatedBuilder(
              animation: _planeController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _planeFade,
                  child: SlideTransition(
                    position: _planeSlide,
                    child: const Icon(Icons.flight, size: 40, color: Colors.white),
                  ),
                );
              },
            ),

            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 2),
                        ),
                        child: Image.asset('assets/images/logo.png', height: 60,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.local_shipping_outlined, size: 56, color: Colors.white)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // App Name
                  SlideTransition(
                    position: _textSlide,
                    child: FadeTransition(
                      opacity: _textFade,
                      child: Column(
                        children: [
                          const Text("JastGo", style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 2)),
                          const SizedBox(height: 8),
                          Text("Jastip Luar Negeri Aman & Terpercaya", style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6), letterSpacing: 0.5)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Loading indicator
            Positioned(
              bottom: 60,
              left: 0, right: 0,
              child: FadeTransition(
                opacity: _textFade,
                child: const Center(
                  child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white38, strokeWidth: 2)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
