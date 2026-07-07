import 'package:http/http.dart' as http;

void main() async {
  var request = http.MultipartRequest('POST', Uri.parse('http://jastiplocal5.test/api/test_update_product'));
  // Simulate what api_service does
  request.fields['_method'] = 'PUT';
  request.fields['varian_names[0]'] = 'TestVarian';
  
  var response = await request.send();
  print(response.statusCode);
  var body = await response.stream.bytesToString();
  print(body);
}
