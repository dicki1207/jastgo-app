import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/db_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../../services/api_service.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class ChatDetailScreen extends StatefulWidget {
  final int contactId;
  final String contactName;
  final String? avatarUrl;
  final Map<String, dynamic>? productContext;

  const ChatDetailScreen({
    super.key, 
    required this.contactId, 
    required this.contactName, 
    this.avatarUrl,
    this.productContext,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  List<dynamic> _messages = [];
  bool _isLoading = true;
  String? _error;
  bool _isSending = false;
  File? _selectedImage;
  int? _myUserId;
  dynamic _pusher; // Use dynamic if pusher_channels_flutter hasn't loaded well, or import it
  bool _isFirstMessageWithContext = true;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
  }

  @override
  void dispose() {
    _disconnectPusher();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  
  Future<void> _disconnectPusher() async {
    try {
      if (_pusher != null) {
        await _pusher.unsubscribe(channelName: 'chat.${widget.contactId}');
        await _pusher.disconnect();
      }
    } catch (e) {
      debugPrint("Pusher disconnect error: $e");
    }
  }

  Future<void> _initPusher() async {
    try {
      final pusher = PusherChannelsFlutter.getInstance();
      _pusher = pusher;
      
      await pusher.init(
        apiKey: "24fe0ad27487bd179bc4",
        cluster: "ap1",
        onEvent: (event) {
          if (event.eventName == 'message.sent') {
            // Re-fetch messages or append to state when a new message arrives
            _fetchMessages(isPusherEvent: true);
          }
        },
      );
      await pusher.subscribe(channelName: 'chat.${widget.contactId}');
      await pusher.connect();
    } catch (e) {
      debugPrint("Pusher error: $e");
    }
  }

  Future<void> _fetchMessages({bool isPusherEvent = false}) async {
    try {
      final token = await DbHelper.getToken();
      if (token == null) return;
      
      if (_myUserId == null) {
        final profile = await ApiService.getProfile(token);
        if (profile['success'] == true) {
          _myUserId = profile['data']['id'];
          _initPusher();
        }
      }

      final data = await ApiService.getChatMessages(token, widget.contactId.toString());
      if (mounted) {
        setState(() {
          bool isNewMessage = _messages.length != data.length;
          _messages = data;
          _error = null;

          if ((isNewMessage || isPusherEvent) && _scrollController.hasClients) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _scrollController.animateTo(
                _scrollController.position.maxScrollExtent,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            });
          }
        });
      }
    } catch (e) {
      if (!isPusherEvent && mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    } finally {
      if (!isPusherEvent && mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50, // Kompres ukuran agar tidak lebih dari 2MB (batas server)
    );
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _sendMessage() async {
    String text = _messageController.text.trim();
    if (text.isEmpty && _selectedImage == null && widget.productContext == null) return;

    setState(() {
      _isSending = true;
    });

    try {
      final token = await DbHelper.getToken();
      if (token != null) {
        http.MultipartFile? attachmentFile;
        
        if (_isFirstMessageWithContext && widget.productContext != null) {
          String productName = widget.productContext!['nama_barang'] ?? '';
          
          double parsedPrice = double.tryParse(widget.productContext!['harga']?.toString() ?? '0') ?? 0.0;
          String productPrice = parsedPrice.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
          
          if (text.isNotEmpty) {
             text = "Terkait barang:\n📦 $productName\n💵 Rp $productPrice\n\n💬: $text";
          } else {
             text = "Terkait barang:\n📦 $productName\n💵 Rp $productPrice";
          }
          
          String? rawGambar = widget.productContext!['gambar'];
          if (rawGambar != null) {
            String productImg = rawGambar.startsWith('http') ? rawGambar : '${ApiService.baseUrl.replaceAll('/api', '')}/storage/$rawGambar';
            try {
              final response = await http.get(Uri.parse(productImg));
              if (response.statusCode == 200) {
                 attachmentFile = http.MultipartFile.fromBytes(
                   'attachment', 
                   response.bodyBytes, 
                   filename: 'product_context_${DateTime.now().millisecondsSinceEpoch}.jpg'
                 );
              }
            } catch (e) {
              debugPrint("Failed to download context image: $e");
            }
          }
          
          _isFirstMessageWithContext = false;
        }

          if (_selectedImage != null) {
            attachmentFile = await http.MultipartFile.fromPath('attachment', _selectedImage!.path);
          }

          final sendResult = await ApiService.sendChatMessage(
            token: token,
            receiverId: widget.contactId.toString(),
            message: text,
            attachment: attachmentFile,
          );

          _messageController.clear();
          setState(() {
            _selectedImage = null;
            if (sendResult['success'] == true && sendResult['data'] != null) {
              _messages.insert(0, sendResult['data']);
            }
          });
          
          if (sendResult['success'] != true) {
            _fetchMessages();
          } else {
            Future.delayed(const Duration(milliseconds: 100), () {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  0.0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                );
              }
            });
          }
      }
    } catch (e) {
      if (mounted) {
        String errorMsg = e.toString().replaceAll("Exception: ", "");
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(errorMsg),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  Future<void> _confirmDeleteMessage(int messageId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pesan?'),
        content: const Text('Pesan ini akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _deleteMessage(messageId);
    }
  }

  Future<void> _deleteMessage(int messageId) async {
    try {
      final token = await DbHelper.getToken();
      if (token == null) return;
      
      final res = await ApiService.deleteChatMessage(token, messageId);
      if (res['status'] == 'success' || res['success'] == true) {
        // Hapus dari state lokal
        if (mounted) {
          setState(() {
            _messages.removeWhere((msg) => msg['id'] == messageId);
          });
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pesan dihapus")));
        }
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? "Gagal menghapus pesan")));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2C3E50)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.blueGrey,
              backgroundImage: widget.avatarUrl != null ? CachedNetworkImageProvider(widget.avatarUrl!) : null,
              child: widget.avatarUrl == null
                  ? Text(
                      widget.contactName[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.contactName,
                    style: const TextStyle(color: Color(0xFF2C3E50), fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Text("Online", style: TextStyle(color: Colors.green, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF2980B9)))
                : _error != null
                    ? Center(child: Text("Error: $_error"))
                    : _messages.isEmpty
                        ? const Center(child: Text("Belum ada pesan. Mulai obrolan!"))
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: _messages.length,
                            itemBuilder: (context, index) {
                              final msg = _messages[index];
                              final isMe = msg['is_me'] == true;

                              return GestureDetector(
                                onLongPress: isMe && msg['id'] != null
                                    ? () => _confirmDeleteMessage(msg['id'])
                                    : null,
                                child: _buildMessageBubble(
                                  text: msg['text'] ?? '',
                                  time: msg['time'] ?? '',
                                  isMe: isMe,
                                  attachmentUrl: msg['attachment'],
                                ),
                              );
                            },
                          ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble({required String text, required String time, required bool isMe, String? attachmentUrl}) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF2980B9) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 16),
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5, offset: const Offset(0, 2))
          ],
        ),
        // Hapus padding global, kita atur padding per elemen
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (attachmentUrl != null)
              Padding(
                padding: const EdgeInsets.all(4.0), // Padding tipis agar ada border warna bubble
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14), // Sedikit lebih kecil dari border bubble
                  child: CachedNetworkImage(
                    imageUrl: attachmentUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorWidget: (context, url, error) => const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            if (text.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: attachmentUrl != null ? 4 : 10,
                  bottom: 4,
                ),
                child: Text(
                  text,
                  style: TextStyle(color: isMe ? Colors.white : const Color(0xFF2C3E50), fontSize: 14),
                ),
              ),
            Padding(
              padding: EdgeInsets.only(
                left: 16, 
                right: 16, 
                bottom: 10, 
                top: text.isEmpty && attachmentUrl != null ? 6 : 0
              ),
              child: Text(
                time,
                style: TextStyle(color: isMe ? Colors.white70 : Colors.grey, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    final List<String> quickReplies = [
      "Apakah barang ini masih ada?",
      "Bisa nego harganya?",
      "Berapa lama estimasi pengirimannya?",
      "Bisa request warna/ukuran lain?",
    ];

    String? productImg;
    if (widget.productContext != null) {
      if (widget.productContext!['gambar'] != null) {
        String path = widget.productContext!['gambar'];
        if (path.startsWith('http')) {
          productImg = path;
        } else {
          final base = ApiService.baseUrl.replaceAll('/api', '');
          productImg = '$base/storage/$path';
        }
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          if (widget.productContext != null && _isFirstMessageWithContext)
            Container(
              margin: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2)),
                ],
              ),
              child: Row(
                children: [
                  if (productImg != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: productImg,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => Container(width: 50, height: 50, color: Colors.grey.shade200, child: const Icon(Icons.broken_image, color: Colors.grey)),
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.productContext!['nama_barang'] ?? 'Produk',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Builder(
                          builder: (context) {
                            double parsedPrice = double.tryParse(widget.productContext!['harga']?.toString() ?? '0') ?? 0.0;
                            String formattedPrice = parsedPrice.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
                            return Text(
                              "Rp $formattedPrice",
                              style: const TextStyle(color: Color(0xFF2980B9), fontWeight: FontWeight.bold, fontSize: 13),
                            );
                          }
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                    onPressed: () {
                      setState(() {
                        _isFirstMessageWithContext = false;
                      });
                    },
                  )
                ],
              ),
            ),
          
          if (widget.productContext != null && _isFirstMessageWithContext)
            Container(
              height: 40,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: quickReplies.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    backgroundColor: Colors.blue.shade50,
                    side: BorderSide(color: Colors.blue.shade200),
                    label: Text(quickReplies[index], style: TextStyle(color: Colors.blue.shade800, fontSize: 12)),
                    onPressed: () {
                      _messageController.text = quickReplies[index];
                    },
                  ),
                );
              },
            ),
          ),

        if (_selectedImage != null)
          Container(
            padding: const EdgeInsets.only(left: 16, top: 8, bottom: 4),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(_selectedImage!, width: 80, height: 80, fit: BoxFit.cover),
                ),
                Positioned(
                  right: -8,
                  top: -8,
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedImage = null),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black87),
                      child: const Icon(Icons.close, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), offset: const Offset(0, -2), blurRadius: 10)
            ],
          ),
          child: SafeArea(
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file, color: Colors.grey),
                  onPressed: _pickImage,
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: "Ketik pesan...",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _isSending ? null : _sendMessage,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Color(0xFF2980B9),
                        shape: BoxShape.circle,
                      ),
                      child: _isSending
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
