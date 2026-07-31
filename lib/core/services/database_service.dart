import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/cart/data/models/cart_item_model.dart';
import '../../features/admin/data/models/product_model.dart';
import '../../features/profile/data/models/order_model.dart';
import '../../features/profile/data/models/payment_model.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

class DatabaseService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // --- CART ---
  
  Stream<List<CartItemModel>> getUserCart(String uid) {
    return _db.ref('store/carts/$uid').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      final items = <CartItemModel>[];
      data.forEach((key, value) {
        if (value is Map) {
          try {
            // Need to parse product manually since it's nested or just ID. 
            // Wait, normally we store the whole product snapshot or just ID.
            // Storing the whole product makes it easier, but sync might be off if product changes.
            // I'll assume we store { 'product': { ... }, 'quantity': X }
            final productMap = value['product'] as Map<dynamic, dynamic>?;
            final quantity = value['quantity'] as int? ?? 1;
            
            if (productMap != null) {
              final product = ProductModel.fromMap(productMap, key.toString());
              items.add(CartItemModel(product: product, quantity: quantity));
            }
          } catch (e) {
            // Ignore corrupted items
          }
        }
      });
      return items;
    });
  }

  Future<void> updateCartItem(String uid, CartItemModel item) async {
    // Save under the product ID
    final ref = _db.ref('store/carts/$uid/${item.product.id}');
    await ref.set({
      'product': item.product.toMap(),
      'quantity': item.quantity,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> removeFromCart(String uid, String productId) async {
    await _db.ref('store/carts/$uid/$productId').remove();
  }

  Future<void> clearCart(String uid) async {
    await _db.ref('store/carts/$uid').remove();
  }

  // --- WISHLIST ---
  
  Stream<List<String>> getWishlist(String uid) {
    return _db.ref('store/wishlists/$uid').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      final items = <String>[];
      data.forEach((key, value) {
        if (value == true) {
          items.add(key.toString());
        }
      });
      return items;
    });
  }

  Future<void> toggleWishlist(String uid, String productId, bool isFavorite) async {
    final ref = _db.ref('store/wishlists/$uid/$productId');
    if (isFavorite) {
      await ref.set(true);
    } else {
      await ref.remove();
    }
  }

  // --- ORDERS ---

  Future<void> placeOrder(String uid, OrderModel order) async {
    // Save to user orders
    await _db.ref('store/orders/$uid/${order.id}').set(order.toMap());
    // Save to global orders
    await _db.ref('store/orders_all/${order.id}').set(order.toMap());
  }

  Stream<List<OrderModel>> getUserOrders(String uid) {
    return _db.ref('store/orders/$uid').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      final orders = <OrderModel>[];
      data.forEach((key, value) {
        if (value is Map) {
          try {
            orders.add(OrderModel.fromMap(value, key.toString()));
          } catch (e) {
            // Ignore corrupted orders
          }
        }
      });
      
      // Sort by newest first
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    });
  }

  Stream<List<OrderModel>> getAllOrdersStream() {
    return _db.ref('store/orders_all').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      final orders = <OrderModel>[];
      data.forEach((key, value) {
        if (value is Map) {
          try {
            orders.add(OrderModel.fromMap(value, key.toString()));
          } catch (e) {
            // Ignore corrupted orders
          }
        }
      });
      
      // Sort by newest first
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    });
  }

  Future<void> updateOrderStatus(String userId, String orderId, String status) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final Map<String, dynamic> updates = {
      'status': status,
      'orderStatus': status,
      'updatedAt': timestamp,
    };
    if (status == 'Delivered') {
      updates['paymentStatus'] = 'Paid';
    }
    
    // Update user order status
    await _db.ref('store/orders/$userId/$orderId').update(updates);
    // Update global order status
    await _db.ref('store/orders_all/$orderId').update(updates);
  }

  Future<void> savePaymentDetails(PaymentModel payment) async {
    await _db.ref('store/payments/${payment.orderId}').set(payment.toMap());
    // Also update order's payment status to Success/Paid
    await _db.ref('store/orders/${payment.userId}/${payment.orderId}').update({
      'paymentStatus': payment.paymentStatus,
    });
    await _db.ref('store/orders_all/${payment.orderId}').update({
      'paymentStatus': payment.paymentStatus,
    });
  }
}
