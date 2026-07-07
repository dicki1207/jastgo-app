import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/db_helper.dart';
import '../../services/api_service.dart';
import 'chat_detail_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<dynamic> _contacts = [];
  bool _isLoading = true;
  String? _error;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _fetchContacts();
    // Smart Polling: Fetch setiap 3 detik
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _fetchContacts(isPolling: true);
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchContacts({bool isPolling = false}) async {
    try {
      final token = await DbHelper.getToken();
      if (token == null) {
        if (mounted && !isPolling) {
          setState(() {
            _error = "Silakan login terlebih dahulu untuk mengakses pesan.";
            _isLoading = false;
          });
        }
        return;
      }

      final data = await ApiService.getChatContacts(token);
      if (mounted) {
        setState(() {
          _contacts = data;
          _error = null;
        });
      }
    } catch (e) {
      if (!isPolling && mounted) {
        setState(() {
          _error = "Gagal memuat kontak chat, pastikan Anda sudah login.";
        });
      }
    } finally {
      if (!isPolling && mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          "Pesan",
          style: TextStyle(color: Color(0xFF2C3E50), fontSize: 24, fontWeight: FontWeight.w800),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2980B9)))
          : _error != null
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(32),
                  children: [
                    const SizedBox(height: 100),
                    Icon(Icons.lock_outline, size: 100, color: Colors.grey.shade300),
                    const SizedBox(height: 24),
                    Text("Akses Terkunci", textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                    const SizedBox(height: 12),
                    Text(_error!, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.grey.shade500, height: 1.5)),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/login'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C3E50),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Masuk / Daftar Akun", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ],
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    await _fetchContacts();
                  },
                  color: const Color(0xFF2980B9),
                  child: _contacts.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.7,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey.shade300),
                                    const SizedBox(height: 16),
                                    Text("Belum ada pesan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
                                    const SizedBox(height: 8),
                                    Text("Mulai chat untuk\nberkonsultasi mengenai pesanan Anda.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _contacts.length,
                          separatorBuilder: (context, index) => const Divider(height: 1, indent: 80),
                          itemBuilder: (context, index) {
                            final chat = _contacts[index];
                            final unreadCount = chat['unread_count'] ?? 0;
                            final name = chat['name'] ?? 'User';
                            final avatar = chat['avatar'];

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              leading: CircleAvatar(
                                radius: 28,
                                backgroundColor: Colors.blueGrey,
                                backgroundImage: avatar != null ? CachedNetworkImageProvider(avatar) : null,
                                child: avatar == null
                                    ? Text(
                                        name[0].toUpperCase(),
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                                      )
                                    : null,
                              ),
                              title: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      name,
                                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF2C3E50)),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (unreadCount > 0)
                                    const Text(
                                      "Baru",
                                      style: TextStyle(fontSize: 12, color: Color(0xFF2980B9), fontWeight: FontWeight.bold),
                                    ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        unreadCount > 0 ? "Ada pesan baru" : "Ketuk untuk melihat percakapan",
                                        style: TextStyle(color: unreadCount > 0 ? const Color(0xFF2C3E50) : Colors.grey.shade600, fontWeight: unreadCount > 0 ? FontWeight.w600 : FontWeight.normal),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (unreadCount > 0)
                                      Container(
                                        margin: const EdgeInsets.only(left: 8),
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(color: Color(0xFF2980B9), shape: BoxShape.circle),
                                        child: Text(
                                          unreadCount.toString(),
                                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatDetailScreen(
                                      contactId: chat['id'],
                                      contactName: name,
                                      avatarUrl: avatar,
                                    ),
                                  ),
                                ).then((_) => _fetchContacts()); // Refresh on back
                              },
                            );
                          },
                        ),
                ),
    );
  }
}
