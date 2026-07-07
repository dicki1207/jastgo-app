import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartService {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  final ValueNotifier<List<CartItem>> cartItems = ValueNotifier([]);

  void addToCart(Product product) {
    final index = cartItems.value.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      cartItems.value[index].quantity++;
    } else {
      cartItems.value.add(CartItem(product: product));
    }
    // force update
    cartItems.value = List.from(cartItems.value);
  }

  void removeFromCart(String productId) {
    cartItems.value.removeWhere((item) => item.product.id == productId);
    cartItems.value = List.from(cartItems.value);
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }
    final index = cartItems.value.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      cartItems.value[index].quantity = quantity;
      cartItems.value = List.from(cartItems.value);
    }
  }

  int getTotalPrice() {
    int total = 0;
    for (var item in cartItems.value) {
      total += item.product.price * item.quantity;
    }
    return total;
  }
}

final cartService = CartService();
