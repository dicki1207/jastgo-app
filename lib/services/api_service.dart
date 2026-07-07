// ignore_for_file: use_null_aware_elements
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../main.dart';
import 'package:http/http.dart' as http;
import 'db_helper.dart';

class ApiService {

  static dynamic _processResponse(http.Response response) {
    if (response.statusCode == 401) {
      if (response.request != null && !response.request!.url.path.endsWith('/login')) {
        DbHelper.deleteToken();
        if (globalNavigatorKey.currentContext != null) {
          ScaffoldMessenger.of(globalNavigatorKey.currentContext!).showSnackBar(
            const SnackBar(content: Text("Sesi Anda telah berakhir. Silakan login kembali."), backgroundColor: Colors.red),
          );
          globalNavigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (route) => false);
        }
        throw Exception("Sesi kadaluarsa");
      }
    }
    return jsonDecode(response.body);
  }

  // ============================================================
  // GANTI IP DI BAWAH DENGAN IP KOMPUTER ANDA!
  // Jalankan "ipconfig" di terminal untuk melihat IPv4 Address
  // ============================================================
  // GANTI URL DI BAWAH INI SESUAI ALAT UJI ANDA:
  // Jika pakai Emulator Android: 'http://10.0.2.2:8000/api'
  // Jika pakai HP Fisik / WiFi  : 'http://192.168.X.X:8000/api' (Ganti dengan IP Laptop Anda)
  // Jika pakai Web Browser      : 'http://127.0.0.1:8000/api'
  static const String baseUrl = 'http://10.193.206.148:8000/api';
  // Untuk emulator Android gunakan: http://10.0.2.2:8000/api
  // Untuk HP fisik gunakan IP komputer: http://192.168.x.x:8000/api

  /// Helper untuk upload file (Multipart)
  static Future<Map<String, dynamic>> multipartRequest(
    String endpoint, {
    required String method,
    String? token,
    Map<String, String>? fields,
    http.MultipartFile? file,
    List<http.MultipartFile>? filesList,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final request = http.MultipartRequest(method, uri);

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = 'application/json';

    if (fields != null) {
      request.fields.addAll(fields);
    }
    if (file != null) {
      request.files.add(file);
    }
    if (filesList != null) {
      request.files.addAll(filesList);
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return _processResponse(response);
    } else {
      String errMsg = 'Terjadi kesalahan pada server (${response.statusCode})';
      try {
        final bodyJson = jsonDecode(response.body);
        if (bodyJson['message'] != null) {
          errMsg = bodyJson['message'];
        } else if (bodyJson['error'] != null) {
          errMsg = bodyJson['error'];
        }
      } catch (_) {}
      throw Exception(errMsg);
    }
  }

  /// Register user baru
  static Future<Map<String, dynamic>> register({
    required String name,
    String? namaLengkap,
    required String email,
    String? noHp,
    String? alamat,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'nama_lengkap': namaLengkap,
        'email': email,
        'no_hp': noHp,
        'alamat': alamat,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );

    return _processResponse(response);
  }

  /// Verifikasi OTP Pendaftaran
  static Future<Map<String, dynamic>> verifyRegisterOtp(String email, String otp) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register/verify-otp'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'email': email, 'otp': otp}),
    );
    return _processResponse(response);
  }

  /// Login user
  static Future<Map<String, dynamic>> updateJastiperProfile({
    String? namaToko,
    String? kotaToko,
    String? alamat,
    String? deskripsiToko,
    String? coverImagePath,
  }) async {
    final token = await DbHelper.getToken();
    
    Map<String, String> fields = {};
    if (namaToko != null) fields['nama_toko'] = namaToko;
    if (kotaToko != null) fields['kota_toko'] = kotaToko;
    if (alamat != null) fields['alamat'] = alamat;
    if (deskripsiToko != null) fields['deskripsi_toko'] = deskripsiToko;
    
    List<http.MultipartFile> filesList = [];
    if (coverImagePath != null && coverImagePath.isNotEmpty) {
      filesList.add(await http.MultipartFile.fromPath('foto_cover', coverImagePath));
    }
    
    return await multipartRequest(
      '/jastiper/profile',
      method: 'POST',
      token: token,
      fields: fields.isNotEmpty ? fields : null,
      filesList: filesList.isEmpty ? null : filesList,
    );
  }
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    return _processResponse(response);
  }

  /// Login with Google
  static Future<Map<String, dynamic>> googleLogin({
    required String email,
    required String name,
    required String googleId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login/google'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'name': name,
        'google_id': googleId,
      }),
    );

    return _processResponse(response);
  }

  // ==========================================
  // FORGOT PASSWORD
  // ==========================================

  static Future<Map<String, dynamic>> sendOtp(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/forgot-password/send-otp'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    final response = await http.post(
      Uri.parse('$baseUrl/forgot-password/verify-otp'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'email': email, 'otp': otp}),
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> resetPassword({required String email, required String otp, required String password, required String passwordConfirmation}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/forgot-password/reset'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({
          'email': email,
          'otp': otp,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );
      return _processResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Gagal mereset kata sandi: $e'};
    }
  }

  static Future<Map<String, dynamic>> updatePayment({
    required String token,
    required String invoiceNumber,
    required String paymentMethod,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/pesanan/$invoiceNumber/update-payment'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'payment_method': paymentMethod,
        }),
      );

      final resData = _processResponse(response);
      if (response.statusCode == 200) {
        return resData;
      } else {
        return {'success': false, 'message': resData['message'] ?? 'Gagal menghubungi server'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  static Future<Map<String, dynamic>> simulatePayment({
    required String token,
    required String invoiceNumber,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/pesanan/$invoiceNumber/simulate-payment'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final resData = _processResponse(response);
      if (response.statusCode == 200) {
        return resData;
      } else {
        return {'success': false, 'message': resData['message'] ?? 'Gagal menghubungi server'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  static Future<Map<String, dynamic>> submitLaporan({
    required String token,
    required int terlaporId,
    required String alasan,
    String? buktiFotoPath,
  }) async {
    List<http.MultipartFile> files = [];
    if (buktiFotoPath != null) {
      files.add(await http.MultipartFile.fromPath('bukti_foto', buktiFotoPath));
    }

    return await multipartRequest(
      '/lapor',
      method: 'POST',
      token: token,
      fields: {
        'terlapor_id': terlaporId.toString(),
        'alasan': alasan,
      },
      filesList: files.isNotEmpty ? files : null,
    );
  }

  static Future<Map<String, dynamic>> updateFcmToken(String token, String fcmToken) async {
    return await multipartRequest(
      '/fcm-token',
      method: 'POST',
      token: token,
      fields: {
        'fcm_token': fcmToken,
      },
    );
  }

  // --- Ulasan (Rating) ---
  static Future<Map<String, dynamic>> getJastiperUlasan(int jastiperId) async {
    final response = await http.get(Uri.parse('$baseUrl/jastiper/$jastiperId/ulasan'));
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load ulasan');
    }
  }

  /// Change Password
  static Future<Map<String, dynamic>> changePassword({
    required String token,
    required String oldPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final url = Uri.parse('$baseUrl/change-password');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'current_password': oldPassword,
          'new_password': newPassword,
          'new_password_confirmation': newPasswordConfirmation,
        }),
      );

      return _processResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Koneksi error: $e'};
    }
  }

  /// Upload Bukti Bayar
  static Future<Map<String, dynamic>> uploadBuktiTransfer({
    required String token,
    required int pesananId,
    required String imagePath,
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/pesanan/$pesananId/bayar'));
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    request.files.add(await http.MultipartFile.fromPath('bukti_tf', imagePath));

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);
    return _processResponse(response);
  }

  /// Ajukan Komplain
  static Future<Map<String, dynamic>> ajukanKomplain({
    required String token,
    required int pesananId,
    required String jenisKomplain,
    required String alasan,
    required String penjelasan,
    required List<String> imagePaths,
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/pesanan/$pesananId/komplain'));
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    request.fields['jenis_komplain'] = jenisKomplain;
    request.fields['alasan'] = alasan;
    request.fields['penjelasan'] = penjelasan;

    for (var path in imagePaths) {
      request.files.add(await http.MultipartFile.fromPath('foto_bukti[]', path));
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);
    return _processResponse(response);
  }

  /// Kirim Retur (Oleh Pembeli)
  static Future<Map<String, dynamic>> kirimRetur(String token, int komplainId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/komplain/$komplainId/kirim-retur'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  /// Konfirmasi Terima Retur (Oleh Jastiper)
  static Future<Map<String, dynamic>> terimaRetur(String token, int komplainId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/jastiper/komplain/$komplainId/terima-retur'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  /// Tolak Retur (Sengketa oleh Jastiper)
  static Future<Map<String, dynamic>> tolakRetur(String token, int komplainId, String imagePath) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/jastiper/komplain/$komplainId/tolak-retur'));
    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });
    
    request.files.add(await http.MultipartFile.fromPath('bukti_foto_jastiper', imagePath));

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      return _processResponse(response);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Batalkan Pesanan (Pembeli)
  static Future<Map<String, dynamic>> cancelPesanan(String token, int pesananId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/pesanan/$pesananId/cancel'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  // ==========================================
  // LIVE CHAT
  // ==========================================

  /// Ambil data profil (perlu Bearer Token)
  static Future<Map<String, dynamic>> getProfile(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> registerJastiper({
    required String token,
    required String namaToko,
    required String noHp,
    required String jangkauan,
    required String kotaToko,
    required String alamatToko,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/jastiper/register'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'nama_toko': namaToko,
        'no_hp': noHp,
        'jangkauan': jangkauan,
        'kota_toko': kotaToko,
        'alamat_toko': alamatToko,
      }),
    );

    return _processResponse(response);
  }

  /// Checkout Pesanan
  static Future<Map<String, dynamic>> checkout({
    required String token,
    required List<Map<String, dynamic>> items,
    required String alamatPengiriman,
    required String paymentMethod,
    String? catatan,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/checkout'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'items': items,
        'alamat_pengiriman': alamatPengiriman,
        'payment_method': paymentMethod,
        if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
      }),
    );

    return _processResponse(response);
  }

  // PESANAN DITERIMA (SELESAI)
  static Future<Map<String, dynamic>> terimaPesanan(int id, {File? fotoBukti}) async {
    final token = await DbHelper.getToken();
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/pesanan/$id/terima'));
    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    if (fotoBukti != null) {
      request.files.add(await http.MultipartFile.fromPath('foto_bukti', fotoBukti.path));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _processResponse(response);
  }

  // GET DETAIL PESANAN
  static Future<Map<String, dynamic>> getPesananById(int id) async {
    final token = await DbHelper.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/pesanan/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return _processResponse(response);
    }
    return {'success': false, 'message': 'Gagal mengambil detail pesanan'};
  }

  /// Update Profil & Avatar
  /// Logout (perlu Bearer Token)
  static Future<Map<String, dynamic>> logout(String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/logout'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> getProducts({String? search, int? jastiperId, int? kategoriId, String? sort}) async {
    String url = '$baseUrl/products?';
    if (search != null && search.isNotEmpty) {
      url += 'search=$search&';
    }
    if (jastiperId != null) {
      url += 'jastiper_id=$jastiperId&';
    }
    if (kategoriId != null) {
      url += 'kategori_id=$kategoriId&';
    }
    if (sort != null && sort.isNotEmpty) {
      url += 'sort=$sort&';
    }
    
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> getProductDetail(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/products/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  /// Update Profil & Avatar
  static Future<Map<String, dynamic>> updateProfile({
    required String token,
    String? namaLengkap,
    String? jenisKelamin,
    String? imagePath,
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/profile'));
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    if (namaLengkap != null) request.fields['nama_lengkap'] = namaLengkap;
    if (jenisKelamin != null) request.fields['jenis_kelamin'] = jenisKelamin;
    
    if (imagePath != null) {
      request.files.add(await http.MultipartFile.fromPath('avatar', imagePath));
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);
    return _processResponse(response);
  }

  /// Ambil Riwayat Pesanan
  static Future<Map<String, dynamic>> getPesanan(String token, {String? status}) async {
    try {
      String url = '$baseUrl/pesanan';
      if (status != null && status != 'SEMUA') {
        url += '?status=$status';
      }
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      return _processResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  static Future<List<dynamic>> getChatContacts(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/chat/contacts'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      return _processResponse(response);
    } else {
      throw Exception('Gagal memuat kontak chat');
    }
  }

  static Future<List<dynamic>> getChatMessages(String token, String contactId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/chat/messages/$contactId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      return _processResponse(response);
    } else {
      throw Exception('Gagal memuat pesan');
    }
  }

  static Future<Map<String, dynamic>> sendChatMessage({
    required String token,
    required String receiverId,
    String? message,
    http.MultipartFile? attachment,
  }) async {
    return await multipartRequest(
      '/chat/send',
      method: 'POST',
      token: token,
      fields: {
        'receiver_id': receiverId,
        if (message != null && message.isNotEmpty) 'message': message,
      },
      file: attachment,
    );
  }

  static Future<Map<String, dynamic>> deleteChatMessage(String token, int messageId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/chat/message/$messageId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  // ==========================================
  // REKENING, KATEGORI & PRODUK JASTIPER
  // ==========================================

  static Future<List<dynamic>> getCategories() async {
    final response = await http.get(Uri.parse('$baseUrl/categories'), headers: {'Accept': 'application/json'});
    if (response.statusCode == 200) {
      final res = _processResponse(response);
      return res['data'] ?? [];
    } else {
      throw Exception('Gagal memuat kategori');
    }
  }

  static Future<List<dynamic>> getMyProducts(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/jastiper/products'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      final res = _processResponse(response);
      return res['data'] ?? [];
    } else {
      throw Exception('Gagal memuat daftar barang');
    }
  }

  static Future<dynamic> getNotifikasi(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/notifikasi'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      return _processResponse(response);
    }
    return {'success': false, 'data': []};
  }

  // GET UNREAD NOTIFICATION COUNT
  static Future<int> getUnreadChatCount(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/chat/unread-count'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final data = _processResponse(response);
        if (data['success'] == true) {
          return data['unread_count'] ?? 0;
        }
      }
    } catch (_) {}
    return 0;
  }

  static Future<int> getUnreadNotificationCount(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notifikasi/unread-count'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final data = _processResponse(response);
        if (data['success'] == true) {
          return data['count'] ?? 0;
        }
      }
    } catch (_) {}
    return 0;
  }

  static Future<void> markNotificationAsRead(String token, String notifId) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/notifikasi/$notifId/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
    } catch (_) {}
  }

  static Future<List<dynamic>> getRekening(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/rekening'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      final res = _processResponse(response);
      return res['data'] ?? [];
    } else {
      throw Exception('Gagal memuat rekening');
    }
  }

  static Future<Map<String, dynamic>> addRekening({
    required String token,
    required String namaPenyedia,
    required String namaPemilik,
    required String nomorAkun,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/rekening'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      body: {
        'nama_penyedia': namaPenyedia,
        'nama_pemilik': namaPemilik,
        'nomor_akun': nomorAkun,
      },
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> updateRekening({
    required String token,
    required int id,
    required String namaPenyedia,
    required String namaPemilik,
    required String nomorAkun,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/rekening/$id'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      body: {
        'nama_penyedia': namaPenyedia,
        'nama_pemilik': namaPemilik,
        'nomor_akun': nomorAkun,
      },
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> deleteRekening({
    required String token,
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/rekening/$id'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> addProduct({
    required String token,
    required String namaBarang,
    required String deskripsi,
    required int harga,
    required int stok,
    required int categoryId,
    required String tanggal,
    String? varian,
    List<Map<String, dynamic>>? varians,
    List<String>? imagePaths,
  }) async {
    List<http.MultipartFile> filesList = [];
    if (imagePaths != null && imagePaths.isNotEmpty) {
      for (int i = 0; i < imagePaths.length; i++) {
        // use array brackets to support multiple files in backend
        filesList.add(await http.MultipartFile.fromPath('foto_barang[]', imagePaths[i]));
      }
    }
    
    Map<String, String> requestFields = {
      'nama_barang': namaBarang,
      'deskripsi': deskripsi,
      'harga': harga.toString(),
      'stok': stok.toString(),
      'kategori_id': categoryId.toString(),
      'tanggal_input': tanggal,
    };

    if (varians != null && varians.isNotEmpty) {
      for (int i = 0; i < varians.length; i++) {
        requestFields['varian_names[$i]'] = varians[i]['nama'];
        if (varians[i]['gambar'] != null && varians[i]['gambar'].toString().isNotEmpty) {
          filesList.add(await http.MultipartFile.fromPath('varian_images_$i', varians[i]['gambar']));
        } else if (varians[i]['gambarUrl'] != null && varians[i]['gambarUrl'].toString().isNotEmpty) {
          requestFields['varian_old_images_$i'] = varians[i]['gambarUrl'];
        }
      }
    } else if (varian != null && varian.isNotEmpty) {
      requestFields['varian'] = varian;
    }

    return await multipartRequest(
      '/jastiper/products',
      method: 'POST',
      token: token,
      fields: requestFields,
      filesList: filesList.isEmpty ? null : filesList,
    );
  }

  static Future<Map<String, dynamic>> updateProduct({
    required String token,
    required int productId,
    required String namaBarang,
    required String deskripsi,
    required int harga,
    required int stok,
    required int categoryId,
    required String tanggal,
    String? varian,
    List<Map<String, dynamic>>? varians,
    List<String>? imagePaths,
  }) async {
    List<http.MultipartFile> filesList = [];
    if (imagePaths != null && imagePaths.isNotEmpty) {
      for (int i = 0; i < imagePaths.length; i++) {
        filesList.add(await http.MultipartFile.fromPath('foto_barang[]', imagePaths[i]));
      }
    }
    
    Map<String, String> requestFields = {
      'nama_barang': namaBarang,
      'deskripsi': deskripsi,
      'harga': harga.toString(),
      'stok': stok.toString(),
      'kategori_id': categoryId.toString(),
      'tanggal_input': tanggal,
    };

    if (varians != null && varians.isNotEmpty) {
      for (int i = 0; i < varians.length; i++) {
        requestFields['varian_names[$i]'] = varians[i]['nama'];
        if (varians[i]['gambar'] != null && varians[i]['gambar'].toString().isNotEmpty) {
          filesList.add(await http.MultipartFile.fromPath('varian_images_$i', varians[i]['gambar']));
        } else if (varians[i]['gambarUrl'] != null && varians[i]['gambarUrl'].toString().isNotEmpty) {
          requestFields['varian_old_images_$i'] = varians[i]['gambarUrl'];
        }
      }
    } else if (varian != null && varian.isNotEmpty) {
      requestFields['varian'] = varian;
    }

    return await multipartRequest(
      '/jastiper/products/$productId',
      method: 'POST', // POST karena ada file upload (Laravel support POST form-data untuk replace)
      token: token,
      fields: requestFields,
      filesList: filesList.isEmpty ? null : filesList,
    );
  }

  // ==========================================
  // JASTIPER SALDO & PENCAIRAN DANA
  // ==========================================
  static Future<Map<String, dynamic>> getJastiperSaldo() async {
    final token = await DbHelper.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/jastiper/saldo'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> withdrawSaldo(int rekeningId) async {
    final token = await DbHelper.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/jastiper/withdraw'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'rekening_id': rekeningId,
      }),
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> deleteProduct(String token, int productId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/jastiper/products/$productId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  // ==========================================
  // JASTIPER PESANAN (ORDER MANAGEMENT)
  // ==========================================
  static Future<Map<String, dynamic>> getJastiperOrders() async {
    final token = await DbHelper.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/jastiper/pesanan'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> updateJastiperOrderStatus({
    required int pesananId,
    required String status,
    String? noResi,
    String? jasaPengiriman,
  }) async {
    final token = await DbHelper.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/jastiper/pesanan/$pesananId/update-status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'status_pesanan': status,
        if (noResi != null) 'no_resi': noResi,
        if (jasaPengiriman != null) 'jasa_pengiriman': jasaPengiriman,
      }),
    );
    return _processResponse(response);
  }

  // ==========================================
  // LACAK RESI (Binderbyte)
  // ==========================================

  static Future<Map<String, dynamic>> lacakResi({
    required String token,
    required String resi,
    required String kurir,
  }) async {
    final uri = Uri.parse('$baseUrl/tracking/lacak').replace(queryParameters: {
      'resi': resi,
      'kurir': kurir,
    });
    final response = await http.get(uri, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> daftarKurir(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tracking/kurir'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  // GET NOTIFICATIONS
  static Future<Map<String, dynamic>> getNotifications(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/notifikasi'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> kirimReturOtomatis(String token, int komplainId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/komplain/$komplainId/kirim-retur'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  // FOLLOW / UNFOLLOW JASTIPER
  static Future<Map<String, dynamic>> followJastiper(int jastiperId) async {
    final token = await DbHelper.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/jastiper/$jastiperId/follow'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> unfollowJastiper(int jastiperId) async {
    final token = await DbHelper.getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/jastiper/$jastiperId/unfollow'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> getJastiperProfile(int jastiperId) async {
    final token = await DbHelper.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/jastiper/$jastiperId/profile'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return _processResponse(response);
  }
}

