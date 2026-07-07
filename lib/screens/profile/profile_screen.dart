import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import '../auth/login_screen.dart';
import '../jastiper/jastiper_registration_screen.dart';
import '../jastiper/jastiper_dashboard.dart';
import '../common/help_center_screen.dart';
import 'privacy_policy_screen.dart';
import 'about_screen.dart';
import 'address_screen.dart';
import 'rekening_screen.dart';
import '../buyer/request_barang/my_requests_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  bool _isLoading = true;

  static const Color _navy = Color(0xFF1B2838);
  static const Color _navyLight = Color(0xFF2C3E50);
  static const Color _accentOrange = Color(0xFF2980B9);
  static const Color _bgColor = Color(0xFFF0F2F5);

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final token = await DbHelper.getToken();
      if (token == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final data = await ApiService.getProfile(token);
      if (data['success'] == true && mounted) {
        setState(() {
          _user = data['data']['user'];
          _isLoading = false;
        });
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sesi telah berakhir atau gagal memuat profil, silakan login ulang.')),
          );
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final token = await DbHelper.getToken();
    if (token != null) {
      await ApiService.logout(token);
    }
    await DbHelper.deleteToken();
    await DbHelper.clearCart();
    try {
      await GoogleSignIn().signOut();
    } catch (e) {
      // ignore error if not logged in via google
    }
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final avatar = _user?['avatar'];
    final avatarUrl = (avatar != null && avatar.toString().isNotEmpty)
        ? (avatar.toString().startsWith('http')
            ? avatar
            : "${ApiService.baseUrl.replaceAll('/api', '')}/storage/$avatar")
        : null;

    final isLoggedIn = _user != null;

    return Scaffold(
      backgroundColor: _bgColor,
      body: RefreshIndicator(
        onRefresh: _fetchProfile,
        color: _accentOrange,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          child: Column(
            children: [
              // ── Header & Floating Card ──
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  _buildHeader(),
                  Positioned(
                    top: 100, // Overlap onto the header
                    left: 0,
                    right: 0,
                    child: _buildUserCard(avatarUrl, isLoggedIn),
                  ),
                ],
              ),
              // Spacer for the absolute positioned card
              const SizedBox(height: 80), 

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // ── Group 1 Menu: Pengaturan Akun ──
                    _buildMenuGroup(
                      children: [
                        _buildMenuItem(
                          icon: Icons.person_outline_rounded,
                          title: tr('profile.profile'),
                          onTap: () {
                            if (!isLoggedIn) {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())).then((_) => _fetchProfile());
                              return;
                            }
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen())).then((_) => _fetchProfile());
                          },
                        ),
                        _buildDivider(),
                        _buildMenuItem(
                          icon: Icons.lock_outline_rounded,
                          title: tr('profile.change_password'),
                          onTap: () {
                            if (!isLoggedIn) {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())).then((_) => _fetchProfile());
                              return;
                            }
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const ChangePasswordScreen()));
                          },
                        ),
                        _buildDivider(),
                        _buildMenuItem(
                          icon: Icons.location_on_outlined,
                          title: tr('profile.address'),
                          onTap: () {
                            if (!isLoggedIn) {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())).then((_) => _fetchProfile());
                              return;
                            }
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const AddressScreen()));
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Group 2 Menu: Aktivitas & Jastip ──
                    _buildMenuGroup(
                      children: [
                        _buildMenuItem(
                          icon: Icons.list_alt_rounded,
                          title: 'Request Barang Saya',
                          onTap: () {
                            if (!isLoggedIn) {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())).then((_) => _fetchProfile());
                              return;
                            }
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const MyRequestsScreen()));
                          },
                        ),
                        _buildDivider(),
                        _buildMenuItem(
                          icon: Icons.account_balance_rounded,
                          title: tr('profile.bank_account'),
                          onTap: () {
                            if (!isLoggedIn) {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())).then((_) => _fetchProfile());
                              return;
                            }
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const RekeningScreen()));
                          },
                        ),
                        _buildDivider(),
                        if (!isLoggedIn || _user?['role'] != 'jastiper') ...[
                          _buildMenuItem(
                            icon: Icons.storefront_rounded,
                            title: 'Daftar Jadi Jastiper',
                            isSpecial: true,
                            onTap: () {
                              if (!isLoggedIn) {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())).then((_) => _fetchProfile());
                                return;
                              }
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const JastiperRegistrationScreen()));
                            },
                          ),
                        ] else ...[
                          _buildMenuItem(
                            icon: Icons.store_mall_directory_rounded,
                            title: 'Toko Saya',
                            isSpecial: true,
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const JastiperDashboard()));
                            },
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Group 3 Menu: Pusat Bantuan ──
                    _buildMenuGroup(
                      children: [
                        _buildMenuItem(
                          icon: Icons.help_outline_rounded,
                          title: 'Pusat Bantuan',
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpCenterScreen()));
                          },
                        ),
                        _buildDivider(),
                        _buildMenuItem(
                          icon: Icons.shield_outlined,
                          title: 'Kebijakan Privasi',
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()));
                          },
                        ),
                        _buildDivider(),
                        _buildMenuItem(
                          icon: Icons.info_outline_rounded,
                          title: 'Tentang JastGo',
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
                          },
                        ),
                        _buildDivider(),
                        _buildMenuItem(
                          icon: Icons.language_rounded,
                          title: tr('profile.change_language'),
                          onTap: () {
                            if (context.locale.languageCode == 'id') {
                              context.setLocale(const Locale('en'));
                            } else {
                              context.setLocale(const Locale('id'));
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // ── Logout / Login Button ──
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: isLoggedIn ? _logout : () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())).then((_) => _fetchProfile());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isLoggedIn ? Colors.white : null,
                          shadowColor: isLoggedIn ? Colors.red.withValues(alpha: 0.2) : _navy.withValues(alpha: 0.3),
                          elevation: isLoggedIn ? 4 : 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: isLoggedIn ? BorderSide(color: Colors.red.shade100) : BorderSide.none,
                          ),
                          padding: EdgeInsets.zero, // For gradient
                        ),
                        child: isLoggedIn
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.logout_rounded, size: 22, color: Colors.red),
                                  const SizedBox(width: 8),
                                  Text(tr('profile.logout'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.red)),
                                ],
                              )
                            : Ink(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [Color(0xFF1B2838), Color(0xFF2980B9)]),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.login_rounded, size: 22, color: Colors.white),
                                      SizedBox(width: 8),
                                      Text("Masuk / Daftar", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ╔══════════════════════════════════════════╗
  // ║              WIDGETS                    ║
  // ╚══════════════════════════════════════════╝

  Widget _buildHeader() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2838), Color(0xFF2980B9)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Text(
            tr('profile.my_account'),
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 0.5),
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard(String? avatarUrl, bool isLoggedIn) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (!isLoggedIn) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())).then((_) => _fetchProfile());
                return;
              }
              Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen())).then((_) => _fetchProfile());
            },
            child: Container(
              padding: const EdgeInsets.all(3), // Border width
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [_accentOrange, Color(0xFF2980B9)]),
              ),
              child: Container(
                padding: const EdgeInsets.all(2), // Inner white spacing
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.grey.shade100,
                  backgroundImage: avatarUrl != null ? CachedNetworkImageProvider(avatarUrl) : null,
                  child: avatarUrl == null ? const Icon(Icons.person_rounded, size: 40, color: Colors.grey) : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isLoggedIn ? ((_user?['nama_lengkap'] != null && _user!['nama_lengkap'].toString().isNotEmpty) ? _user!['nama_lengkap'] : (_user?['name'] ?? 'User')) : 'Belum Login',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _navyLight),
                ),
                const SizedBox(height: 4),
                Text(
                  isLoggedIn ? (_user?['email'] ?? '') : 'Masuk untuk menikmati semua fitur',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                ),
                if (isLoggedIn && _user?['jenis_kelamin'] != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: _bgColor, borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.face_rounded, size: 14, color: Colors.grey.shade700),
                        const SizedBox(width: 4),
                        Text(
                          _user!['jenis_kelamin'],
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  )
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGroup({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 4))
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem({required IconData icon, required String title, required VoidCallback onTap, bool isSpecial = false}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSpecial ? _accentOrange.withValues(alpha: 0.12) : _navyLight.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: isSpecial ? _accentOrange : _navyLight, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: isSpecial ? FontWeight.w700 : FontWeight.w600,
                    fontSize: 15,
                    color: isSpecial ? _accentOrange : Colors.black87,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                child: const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 64, right: 16),
      child: Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
    );
  }
}
