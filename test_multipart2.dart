import 'package:http/http.dart' as http;

void main() async {
  List<Map<String, dynamic>> varians = [
    {'nama': 'Merah', 'gambar': ''},
    {'nama': 'Biru', 'gambar': null}
  ];

  Map<String, String> requestFields = {};
  if (varians != null && varians.isNotEmpty) {
    for (int i = 0; i < varians.length; i++) {
      requestFields['varian_names[$i]'] = varians[i]['nama'];
    }
  }

  var request = http.MultipartRequest('POST', Uri.parse('http://jastiplocal5.test/api/test_variant_upload'));
  request.fields.addAll(requestFields);
  
  var response = await request.send();
  print(response.statusCode);
  var body = await response.stream.bytesToString();
  print(body);
}
