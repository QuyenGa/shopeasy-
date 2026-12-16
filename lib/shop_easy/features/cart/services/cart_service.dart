import 'package:flutter/material.dart';
import '../../product/models/product.dart';
import '../screens/cart_screen.dart';

class CartService {
  static final CartService instance = CartService._();
  CartService._();

  final ValueNotifier<List<CartItem>> items = ValueNotifier<List<CartItem>>([]);

  int get totalCount => items.value.fold<int>(0, (sum, item) => sum + item.quantity);

  void addProduct(Product product) {
    final current = List<CartItem>.from(items.value);
    final cartId = 'api_${product.id}';
    final idx = current.indexWhere((e) => e.id == cartId);
    if (idx >= 0) {
      current[idx].quantity++;
    } else {
      current.add(
        CartItem(
          id: cartId,
          name: product.title,
          price: product.priceVnd,
          imagePath: product.thumbnail,
          quantity: 1,
        ),
      );
    }
    items.value = current;
  }

  void clear() {
    items.value = [];
  }
}
