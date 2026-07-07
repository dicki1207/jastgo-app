void main() {
  dynamic stok = '5';
  bool isOutOfStock = false;
  try {
    isOutOfStock = (stok ?? 0) <= 0;
  } catch (e) {
    print("Error: $e");
    return;
  }
  print(isOutOfStock);
}
