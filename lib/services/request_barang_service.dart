import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import 'db_helper.dart';

class RequestBarangService {
  static const String baseUrl = ApiService.baseUrl;

  static Future<Map<String, dynamic>> _processResponse(http.Response response) async {
    try {
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Gagal memproses respons server'};
    }
  }

  // 1. Buat Request Baru (Buyer)
  static Future<Map<String, dynamic>> createRequest({
    required String namaBarang,
    String? deskripsi,
    String? hargaTarget,
    String? lokasiAsal,
    String? lokasiTujuan,
    String? fotoPath,
  }) async {
    final token = await DbHelper.getToken();
    if (token == null) return {'success': false, 'message': 'Anda belum login'};

    try {
      final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/request-barang'));
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      request.fields['nama_barang'] = namaBarang;
      if (deskripsi != null) request.fields['deskripsi'] = deskripsi;
      if (hargaTarget != null) request.fields['harga_target'] = hargaTarget;
      if (lokasiAsal != null) request.fields['lokasi_asal'] = lokasiAsal;
      if (lokasiTujuan != null) request.fields['lokasi_tujuan'] = lokasiTujuan;

      if (fotoPath != null) {
        request.files.add(await http.MultipartFile.fromPath('foto', fotoPath));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      return await _processResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // 2. Lihat Request Milik Sendiri (Buyer)
  static Future<Map<String, dynamic>> getMyRequests() async {
    final token = await DbHelper.getToken();
    if (token == null) return {'success': false, 'message': 'Anda belum login'};

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/request-barang/my-requests'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      return await _processResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // 3. Lihat Semua Request Buka (Jastiper)
  static Future<Map<String, dynamic>> getOpenRequests() async {
    final token = await DbHelper.getToken();
    if (token == null) return {'success': false, 'message': 'Anda belum login'};

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/request-barang/open'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      return await _processResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // 4. Berikan Penawaran (Jastiper)
  static Future<Map<String, dynamic>> makeOffer({
    required int requestId,
    required String hargaPenawaran,
    String? catatan,
    String? gambarPath,
  }) async {
    final token = await DbHelper.getToken();
    if (token == null) return {'success': false, 'message': 'Anda belum login'};

    try {
      final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/request-barang/$requestId/offer'));
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      request.fields['harga_penawaran'] = hargaPenawaran;
      if (catatan != null) request.fields['catatan'] = catatan;

      if (gambarPath != null) {
        request.files.add(await http.MultipartFile.fromPath('gambar', gambarPath));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      return await _processResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // 5. Terima Penawaran (Buyer)
  static Future<Map<String, dynamic>> acceptOffer(int offerId) async {
    final token = await DbHelper.getToken();
    if (token == null) return {'success': false, 'message': 'Anda belum login'};

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/request-barang/offer/$offerId/accept'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      return await _processResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteRequest(int requestId) async {
    try {
      final token = await DbHelper.getToken();
      if (token == null) return {'success': false, 'message': 'Unauthenticated'};

      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/request-barang/$requestId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      return await _processResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }
}
