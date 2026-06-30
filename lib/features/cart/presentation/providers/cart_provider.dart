import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/cart_item_model.dart';
import '../../../admin/data/models/product_model.dart';

class CartNotifier extends Notifier<List<CartItemModel>> {
  @override
  List<CartItemModel> build() => [];

  void addItem(ProductModel product) {
    final existingIndex = state.indexWhere((item) => item.product.id == product.id);
    if (existingIndex >= 0) {
      // Increase quantity
      final existingItem = state[existingIndex];
      if (existingItem.quantity < product.stockQuantity) {
        state = [
          ...state.sublist(0, existingIndex),
          existingItem.copyWith(quantity: existingItem.quantity + 1),
          ...state.sublist(existingIndex + 1),
        ];
      }
    } else {
      // Add new
      if (product.stockQuantity > 0) {
        state = [...state, CartItemModel(product: product, quantity: 1)];
      }
    }
  }

  void removeItem(String productId) {
    final existingIndex = state.indexWhere((item) => item.product.id == productId);
    if (existingIndex >= 0) {
      final existingItem = state[existingIndex];
      if (existingItem.quantity > 1) {
        // Decrease quantity
        state = [
          ...state.sublist(0, existingIndex),
          existingItem.copyWith(quantity: existingItem.quantity - 1),
          ...state.sublist(existingIndex + 1),
        ];
      } else {
        // Remove entirely
        state = state.where((item) => item.product.id != productId).toList();
      }
    }
  }

  void clearCart() {
    state = [];
  }

  int get totalItems {
    return state.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    return state.fold(0, (sum, item) => sum + item.totalPrice);
  }

  int getQuantity(String productId) {
    final index = state.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      return state[index].quantity;
    }
    return 0;
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItemModel>>(() {
  return CartNotifier();
});
