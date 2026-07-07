import 'package:flutter/material.dart';
import '../buyer/home_screen.dart';
import '../profile/profile_screen.dart';
import '../buyer/keranjang_screen.dart';
import 'transaksi_screen.dart';
import '../chat/chat_list_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;
  const MainNavigation({super.key, this.initialIndex = 0});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int _selectedIndex;
  int _unreadChatCount = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _syncFcmToken();
    _fetchUnreadChatCount();
  }

  Future<void> _fetchUnreadChatCount() async {
    try {
      final token = await DbHelper.getToken();
      if (token != null) {
        final count = await ApiService.getUnreadChatCount(token);
        if (mounted) {
          setState(() {
            _unreadChatCount = count;
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _syncFcmToken() async {
    try {
      final token = await DbHelper.getToken();
      if (token != null) {
        String? fcmToken = await FirebaseMessaging.instance.getToken();
        if (fcmToken != null) {
          debugPrint("FCM Token: $fcmToken");
          await ApiService.updateFcmToken(token, fcmToken);
        }
      }
    } catch (e) {
      debugPrint("Gagal sync FCM Token: $e");
    }
  }

  final List<Widget> _pages = [
    const HomeScreen(),
    const TransaksiScreen(),
    const KeranjangScreen(),
    const ChatListScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Refresh badge jika tap chat
    if (index == 3) {
      _fetchUnreadChatCount();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -2))],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_pages.length, (index) {
              final isSelected = _selectedIndex == index;
              final item = [
                {'icon': Icons.home, 'label': 'Beranda'},
                {'icon': Icons.receipt_long_outlined, 'label': 'Pesanan'},
                {'icon': Icons.shopping_cart_outlined, 'label': 'Keranjang'},
                {'icon': Icons.chat_bubble_outline, 'label': 'Pesan'},
                {'icon': Icons.person_outline, 'label': 'Profil'},
              ][index];

              return GestureDetector(
                onTap: () => _onItemTapped(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF2C3E50).withValues(alpha: 0.08) : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(item['icon'] as IconData, color: isSelected ? const Color(0xFF2C3E50) : Colors.grey, size: 24),
                            if (index == 3 && _unreadChatCount > 0)
                              Positioned(
                                right: -4,
                                top: -4,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.white, width: 1.5),
                                  ),
                                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                                  child: Center(
                                    child: Text(
                                      _unreadChatCount > 99 ? '99+' : _unreadChatCount.toString(),
                                      style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 8),
                          Text(
                            item['label'] as String,
                            style: const TextStyle(color: Color(0xFF2C3E50), fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ]
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
