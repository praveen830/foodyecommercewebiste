import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'dart:math';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/services/database_service.dart';
import '../../../../core/services/payment_service.dart';
import '../../../profile/data/models/order_model.dart';
import '../../../profile/data/models/payment_model.dart';
import '../../../profile/presentation/providers/address_provider.dart';
import '../providers/cart_provider.dart';
import '../../data/models/cart_item_model.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String _selectedPaymentMethod = 'COD'; // 'COD', 'UPI', 'CARD'
  bool _isLoading = false;

  void _showAddressSelector(BuildContext context, AddressState addressState) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Delivery Address',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (addressState.savedAddresses.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.0),
                  child: Center(
                    child: Text('No saved addresses. Please add one.'),
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: addressState.savedAddresses.length,
                    itemBuilder: (context, index) {
                      final addr = addressState.savedAddresses[index];
                      final isSelected = addr == addressState.selectedAddress;
                      return ListTile(
                        leading: Icon(
                          Icons.location_on,
                          color: isSelected ? Colors.deepOrange : Colors.grey,
                        ),
                        title: Text(
                          addr,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle, color: Colors.deepOrange)
                            : null,
                        onTap: () {
                          ref.read(addressProvider.notifier).selectAddress(addr);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_location_alt_outlined),
                label: const Text('Add / Manage Addresses'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  context.push('/profile/addresses');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _processCODOrder({
    required String uid,
    required List<dynamic> cartItems,
    required double subtotal,
    required double deliveryCharge,
    required double tax,
    required double total,
    required String address,
  }) async {
    setState(() => _isLoading = true);
    try {
      final orderId = 'ORD${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(1000)}';
      final order = OrderModel(
        id: orderId,
        userId: uid,
        items: List<CartItemModel>.from(cartItems),
        subtotal: subtotal,
        deliveryCharge: deliveryCharge,
        tax: tax,
        discount: 0.0,
        totalAmount: total,
        paymentMethod: 'COD',
        paymentStatus: 'Pending',
        status: 'Placed',
        deliveryAddress: address,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save order
      await ref.read(databaseServiceProvider).placeOrder(uid, order);
      
      if (mounted) {
        context.go('/order-success');
      }
      
      // Clear cart
      ref.read(cartProvider.notifier).clearCart();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to place order: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _processRazorpayOrder({
    required String uid,
    required String name,
    required String email,
    required List<dynamic> cartItems,
    required double subtotal,
    required double deliveryCharge,
    required double tax,
    required double total,
    required String address,
  }) async {
    setState(() => _isLoading = true);
    
    final orderId = 'ORD${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(1000)}';

    PaymentService.startRazorpayPayment(
      name: name,
      email: email,
      phone: '9999999999', // Default test phone number
      amount: total,
      description: 'Order Payment for Foody #${orderId.substring(orderId.length - 6)}',
      orderId: orderId,
      prefillMethod: _selectedPaymentMethod == 'UPI' ? 'upi' : 'card',
      onSuccess: (paymentId, razorpayOrderId, signature) async {
        try {
          final order = OrderModel(
            id: orderId,
            userId: uid,
            items: List<CartItemModel>.from(cartItems),
            subtotal: subtotal,
            deliveryCharge: deliveryCharge,
            tax: tax,
            discount: 0.0,
            totalAmount: total,
            paymentMethod: _selectedPaymentMethod,
            paymentStatus: 'Paid',
            status: 'Payment Verified',
            deliveryAddress: address,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          // Backend secure signature verification
          final isVerified = await PaymentService.verifyPaymentOnBackend(
            razorpayOrderId: razorpayOrderId.isNotEmpty ? razorpayOrderId : 'fake_order_id',
            razorpayPaymentId: paymentId,
            razorpaySignature: signature,
            orderDetails: order.toMap(),
          );

          if (isVerified) {
            // Log payment details
            final payment = PaymentModel(
              paymentId: paymentId,
              orderId: orderId,
              userId: uid,
              transactionId: paymentId,
              amount: total,
              currency: 'INR',
              paymentMethod: _selectedPaymentMethod,
              paymentStatus: 'Verified',
              paymentTime: DateTime.now(),
            );

            await ref.read(databaseServiceProvider).placeOrder(uid, order);
            await ref.read(databaseServiceProvider).savePaymentDetails(payment);

            if (mounted) {
              context.go('/order-success');
            }
            
            // Clear cart
            ref.read(cartProvider.notifier).clearCart();
          } else {
            throw Exception('Payment signature verification failed. Tampering detected.');
          }
        } catch (e) {
          if (mounted) {
            setState(() => _isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Payment verification failed: $e'), backgroundColor: Colors.red),
            );
          }
        }
      },
      onFailure: (error) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Payment failed / cancelled: $error'), backgroundColor: Colors.red),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final user = ref.watch(currentUserProvider);
    final userModel = ref.watch(userModelProvider).value;
    final addressState = ref.watch(addressProvider);

    if (cartItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const Center(child: Text('Your cart is empty.')),
      );
    }

    final double subtotal = cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
    final double deliveryCharge = 30.0;
    final double tax = subtotal * 0.18; // 18% GST/Taxes
    final double grandTotal = subtotal + deliveryCharge + tax;

    final String activeAddress = addressState.selectedAddress;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. ZOMATO DELIVERY CARD
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.location_on, color: Colors.deepOrange, size: 24),
                            SizedBox(width: 8),
                            Text(
                              'Delivery at Home',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          activeAddress,
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.4),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => _showAddressSelector(context, addressState),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Change or add new address',
                            style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 2. ORDERED PRODUCTS CARD
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Items Ordered',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 12),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: cartItems.length,
                          itemBuilder: (context, index) {
                            final item = cartItems[index];
                            final product = item.product;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: product.imageUrls.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: product.imageUrls.first,
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            width: 50,
                                            height: 50,
                                            color: Colors.grey.shade100,
                                            child: const Icon(Icons.fastfood, color: Colors.grey),
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '₹${product.price} x ${item.quantity}',
                                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '₹${item.totalPrice.toStringAsFixed(2)}',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 3. BILL DETAILS CARD
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bill Details',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Item Total', style: TextStyle(color: Colors.grey.shade600)),
                            Text('₹${subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w500)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Delivery Fee', style: TextStyle(color: Colors.grey.shade600)),
                            Text('₹${deliveryCharge.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w500)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Govt Taxes & GST (18%)', style: TextStyle(color: Colors.grey.shade600)),
                            Text('₹${tax.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w500)),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.0),
                          child: Divider(height: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Grand Total',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                            Text(
                              '₹${grandTotal.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 4. PAYMENT METHODS CARD
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Select Payment Method',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 12),
                        RadioListTile<String>(
                          value: 'COD',
                          groupValue: _selectedPaymentMethod,
                          title: const Text('Cash on Delivery (COD)'),
                          subtitle: const Text('Pay with cash upon delivery'),
                          activeColor: Colors.deepOrange,
                          secondary: const Icon(Icons.money, color: Colors.green),
                          onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                        ),
                        const Divider(height: 1),
                        RadioListTile<String>(
                          value: 'UPI',
                          groupValue: _selectedPaymentMethod,
                          title: const Text('PhonePe / UPI / GPay'),
                          subtitle: const Text('Pay instantly using any UPI app'),
                          activeColor: Colors.deepOrange,
                          secondary: const Icon(Icons.account_balance_wallet, color: Colors.purple),
                          onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                        ),
                        const Divider(height: 1),
                        RadioListTile<String>(
                          value: 'CARD',
                          groupValue: _selectedPaymentMethod,
                          title: const Text('Credit or Debit Card'),
                          subtitle: const Text('All major domestic & international cards'),
                          activeColor: Colors.deepOrange,
                          secondary: const Icon(Icons.credit_card, color: Colors.blue),
                          onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 80), // Space for sticky bottom bar
              ],
            ),
          ),

          // STICKY BOTTOM BAR (Zomato-inspired)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, -4)),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Grand Total', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          Text(
                            '₹${grandTotal.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            if (user == null) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User login details missing.')));
                              return;
                            }
                            if (activeAddress.isEmpty || activeAddress == 'No address selected') {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select or add a delivery address.')));
                              return;
                            }
                            if (_selectedPaymentMethod == 'COD') {
                              _processCODOrder(
                                uid: user.uid,
                                cartItems: cartItems,
                                subtotal: subtotal,
                                deliveryCharge: deliveryCharge,
                                tax: tax,
                                total: grandTotal,
                                address: activeAddress,
                              );
                            } else {
                              _processRazorpayOrder(
                                uid: user.uid,
                                name: userModel?.name ?? user.displayName ?? 'Customer',
                                email: user.email ?? 'customer@example.com',
                                cartItems: cartItems,
                                subtotal: subtotal,
                                deliveryCharge: deliveryCharge,
                                tax: tax,
                                total: grandTotal,
                                address: activeAddress,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            _selectedPaymentMethod == 'COD' ? 'Place Order' : 'Pay via UPI / Card',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // LOADING OVERLAY
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.deepOrange),
                    SizedBox(height: 16),
                    Text(
                      'Processing Order... Please wait',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
