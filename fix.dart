import 'dart:io';
void main() {
  final file = File('lib/services/api_service.dart');
  var content = file.readAsStringSync();
  final target = '''      Uri.parse('\/jastiper/register'),

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _processResponse(response);
  }''';
  final replacement = '''      Uri.parse('\/jastiper/register'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer \',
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
      Uri.parse('\/checkout'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer \',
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
    var request = http.MultipartRequest('POST', Uri.parse('\/pesanan/\/terima'));
    request.headers.addAll({
      'Authorization': 'Bearer \',
      'Accept': 'application/json',
    });

    if (fotoBukti != null) {
      request.files.add(await http.MultipartFile.fromPath('foto_bukti', fotoBukti.path));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _processResponse(response);
  }''';

  if (content.contains(target)) {
    content = content.replaceFirst(target, replacement);
    file.writeAsStringSync(content);
    print('Fixed');
  } else {
    print('Target not found');
  }
}
