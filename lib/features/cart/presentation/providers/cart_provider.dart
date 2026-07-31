import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/cart_item_model.dart';
import '../../../admin/data/models/product_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/services/database_service.dart';

class CartNotifier extends Notifier<List<CartItemModel>> {
  StreamSubscription? _cartSub;

  @override
  List<CartItemModel> build() {
    final user = ref.watch(currentUserProvider);
    
    // Cleanup previous sub if it exists
    _cartSub?.cancel();
    
    if (user != null) {
      // Sync with Firebase
      final dbService = ref.watch(databaseServiceProvider);
      _cartSub = dbService.getUserCart(user.uid).listen((items) {
        Future.microtask(() => state = items);
      });
      return []; // Return empty initially, stream will populate it
    } else {
      // Return local state if existing, or empty if new
      return [];
    }
  }

  Future<void> addItem(ProductModel product) async {
    final user = ref.read(currentUserProvider);
    final dbService = ref.read(databaseServiceProvider);
    
    final existingIndex = state.indexWhere((item) => item.product.id == product.id);
    
    if (existingIndex >= 0) {
      // Increase quantity
      final existingItem = state[existingIndex];
      if (existingItem.quantity < product.stockQuantity) {
        final updatedItem = existingItem.copyWith(quantity: existingItem.quantity + 1);
        
        // Optimistic update
        state = [
          ...state.sublist(0, existingIndex),
          updatedItem,
          ...state.sublist(existingIndex + 1),
        ];

        if (user != null) {
          dbService.updateCartItem(user.uid, updatedItem).catchError((e) {});
        }
      }
    } else {
      // Add new
      if (product.stockQuantity > 0) {
        final newItem = CartItemModel(product: product, quantity: 1);
        
        // Optimistic update
        state = [...state, newItem];

        if (user != null) {
          dbService.updateCartItem(user.uid, newItem).catchError((e) {});
        }
      }
    }
  }

  Future<void> removeItem(String productId) async {
    final user = ref.read(currentUserProvider);
    final dbService = ref.read(databaseServiceProvider);
    
    final existingIndex = state.indexWhere((item) => item.product.id == productId);
    if (existingIndex >= 0) {
      final existingItem = state[existingIndex];
      if (existingItem.quantity > 1) {
        // Decrease quantity
        final updatedItem = existingItem.copyWith(quantity: existingItem.quantity - 1);
        
        // Optimistic update
        state = [
          ...state.sublist(0, existingIndex),
          updatedItem,
          ...state.sublist(existingIndex + 1),
        ];

        if (user != null) {
          dbService.updateCartItem(user.uid, updatedItem).catchError((e) {});
        }
      } else {
        // Remove entirely
        
        // Optimistic update
        state = state.where((item) => item.product.id != productId).toList();

        if (user != null) {
          dbService.removeFromCart(user.uid, productId).catchError((e) {});
        }
      }
    }
  }

  Future<void> clearCart() async {
    final user = ref.read(currentUserProvider);
    
    // Optimistic update
    state = [];

    if (user != null) {
      ref.read(databaseServiceProvider).clearCart(user.uid).catchError((e) {});
    }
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
