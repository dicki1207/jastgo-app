import re

with open('lib/services/api_service.dart', 'r', encoding='utf-8') as f:
    content = f.read()

replacement = \"\"\"      Uri.parse('\/jastiper/register'),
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
  }\"\"\"

target = \"\"\"      Uri.parse('\/jastiper/register'),

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _processResponse(response);
  }\"\"\"

new_content = content.replace(target, replacement)
with open('lib/services/api_service.dart', 'w', encoding='utf-8') as f:
    f.write(new_content)
