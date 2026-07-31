import '../../../cart/data/models/cart_item_model.dart';
import '../../../admin/data/models/product_model.dart';

class OrderModel {
  final String id; // maps to orderId
  final String userId;
  final List<CartItemModel> items; // maps to orderedItems
  final double subtotal;
  final double deliveryCharge;
  final double tax;
  final double discount;
  final double totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String status; // maps to orderStatus
  final String deliveryAddress;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.deliveryCharge,
    required this.tax,
    required this.discount,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
    required this.deliveryAddress,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderId': id,
      'id': id,
      'userId': userId,
      'orderedItems': items.map((x) => {
        'product': x.product.toMap(),
        'quantity': x.quantity,
      }).toList(),
      'items': items.map((x) => {
        'product': x.product.toMap(),
        'quantity': x.quantity,
      }).toList(),
      'subtotal': subtotal,
      'deliveryCharge': deliveryCharge,
      'tax': tax,
      'discount': discount,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'orderStatus': status,
      'status': status,
      'deliveryAddress': deliveryAddress,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory OrderModel.fromMap(Map<dynamic, dynamic> map, String id) {
    final itemsData = map['orderedItems'] ?? map['items'];
    final List<CartItemModel> items = [];
    if (itemsData is List) {
      for (final x in itemsData) {
        if (x != null) {
          final itemMap = x as Map<dynamic, dynamic>;
          final productMap = itemMap['product'] as Map<dynamic, dynamic>?;
          final qty = itemMap['quantity'] as int? ?? 1;
          String prodId = '';
          if (productMap != null && productMap['id'] != null) {
            prodId = productMap['id'].toString();
          }
          items.add(CartItemModel(
            product: productMap != null ? ProductModel.fromMap(productMap, prodId) : ProductModel.empty(),
            quantity: qty,
          ));
        }
      }
    } else if (itemsData is Map) {
      itemsData.forEach((k, v) {
        if (v != null) {
          final itemMap = v as Map<dynamic, dynamic>;
          final productMap = itemMap['product'] as Map<dynamic, dynamic>?;
          final qty = itemMap['quantity'] as int? ?? 1;
          String prodId = '';
          if (productMap != null && productMap['id'] != null) {
            prodId = productMap['id'].toString();
          }
          items.add(CartItemModel(
            product: productMap != null ? ProductModel.fromMap(productMap, prodId) : ProductModel.empty(),
            quantity: qty,
          ));
        }
      });
    }

    return OrderModel(
      id: id,
      userId: map['userId'] ?? '',
      items: items,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryCharge: (map['deliveryCharge'] as num?)?.toDouble() ?? 0.0,
      tax: (map['tax'] as num?)?.toDouble() ?? 0.0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: map['paymentMethod'] ?? 'COD',
      paymentStatus: map['paymentStatus'] ?? 'Pending',
      status: map['orderStatus'] ?? map['status'] ?? 'Placed',
      deliveryAddress: map['deliveryAddress'] ?? '',
      createdAt: map['createdAt'] != null ? DateTime.fromMillisecondsSinceEpoch((map['createdAt'] as num).toInt()) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.fromMillisecondsSinceEpoch((map['updatedAt'] as num).toInt()) : DateTime.now(),
    );
  }
}
