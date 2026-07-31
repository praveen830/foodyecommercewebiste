import 'dart:convert';
import 'dart:js' as js;
import 'dart:js' show allowInterop;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

class PaymentService {
  static const String keyId = 'rzp_test_TJn3CgcZTcngrX';
  static const String keySecretSimulated = 'U3bvFzZpU2xm9i0j41i9geP5'; // Only used for simulated fallback when backend is offline
  
  // Real backend endpoint URL
  static const String backendVerificationUrl = 'https://us-central1-foodymelo.cloudfunctions.net/verifyRazorpayPayment';

  /// Initiates Razorpay payment using Javascript checkout.js library
  static void startRazorpayPayment({
    required String name,
    required String email,
    required String phone,
    required double amount, // in Rupees (e.g. 150.00)
    required String description,
    required String orderId,
    String? prefillMethod,
    required Function(String paymentId, String razorpayOrderId, String signature) onSuccess,
    required Function(String error) onFailure,
  }) {
    // Razorpay amount is in paise (1 Rupee = 100 paise)
    final int amountInPaise = (amount * 100).round();

    final Map<String, dynamic> options = {
      'key': keyId,
      'amount': amountInPaise,
      'name': 'Foody',
      'description': description,
      'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/120px-Google_%22G%22_logo.svg.png',
      'prefill': {
        'name': name,
        'email': email,
        'contact': phone,
        if (prefillMethod != null) 'method': prefillMethod,
      },
      'notes': {
        'order_id': orderId,
      },
      'theme': {
        'color': '#FF5722', // Deep Orange matching Foody theme
      },
    };

    if (kIsWeb) {
      try {
        js.context.callMethod('openRazorpayCheckout', [
          js.JsObject.jsify(options),
          allowInterop(onSuccess),
          allowInterop(onFailure),
        ]);
      } catch (e) {
        onFailure('Razorpay SDK could not be loaded: $e');
      }
    } else {
      onFailure('Online payments are only supported on Web currently. Please use Cash on Delivery.');
    }
  }

  /// Verifies Razorpay payment signature via secure Firebase Cloud Functions.
  /// If the backend function is not deployed yet, falls back to a simulated signature check
  /// so that the application remains fully functional during local development.
  static Future<bool> verifyPaymentOnBackend({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    required Map<String, dynamic> orderDetails,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(backendVerificationUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
          'orderDetails': orderDetails,
        }),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] == 'success';
      } else {
        debugPrint('Backend signature verification returned status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('---------------- PAYMENT SECURITY WARNING ----------------');
      debugPrint('Could not reach backend verification server: $e');
      debugPrint('Falling back to local signature verification (Development simulation mode)...');
      debugPrint('----------------------------------------------------------');
      
      // Local signature verification fallback for local testing
      final message = '$razorpayOrderId|$razorpayPaymentId';
      final key = utf8.encode(keySecretSimulated);
      final bytes = utf8.encode(message);

      final hmacSha256 = Hmac(sha256, key);
      final digest = hmacSha256.convert(bytes);
      final expectedSignature = digest.toString();

      return expectedSignature == razorpaySignature;
    }
  }
}
