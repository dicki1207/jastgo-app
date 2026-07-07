import 'dart:convert';
void main() {
  var p = json.decode('{\"harga\":\"100000.00\"}');
  print(double.tryParse(p['harga']?.toString() ?? '0')?.toInt() ?? 0);
}
