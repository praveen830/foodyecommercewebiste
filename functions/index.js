const functions = require('firebase-functions');
const admin = require('firebase-admin');
const crypto = require('crypto');

admin.initializeApp();

/**
 * Cloud Function to verify Razorpay Payment Signatures securely.
 * This should be deployed to Firebase Cloud Functions and handles:
 * 1. Signature calculation.
 * 2. Order persistence under /store/orders and /store/orders_all.
 * 3. Payment logging under /store/payments.
 */
exports.verifyRazorpayPayment = functions.https.onRequest(async (req, res) => {
  // Set CORS headers
  res.set('Access-Control-Allow-Origin', '*');
  res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.set('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.status(204).send('');
    return;
  }

  try {
    const { razorpay_order_id, razorpay_payment_id, razorpay_signature, orderDetails } = req.body;
    
    // Kept securely on backend, never exposed in client Flutter code
    const key_secret = 'U3bvFzZpU2xm9i0j41i9geP5';

    if (!razorpay_payment_id || !razorpay_signature || !orderDetails) {
      res.status(400).json({ status: 'failure', message: 'Missing payment parameters.' });
      return;
    }

    // Verify signature
    const text = razorpay_order_id + '|' + razorpay_payment_id;
    const generated_signature = crypto
      .createHmac('sha256', key_secret)
      .update(text)
      .digest('hex');

    if (generated_signature === razorpay_signature) {
      const db = admin.database();
      const orderId = orderDetails.id || orderDetails.orderId;
      const userId = orderDetails.userId;

      // Update payment status to paid
      orderDetails.paymentStatus = 'Paid';
      orderDetails.status = 'Payment Verified';
      orderDetails.orderStatus = 'Payment Verified';
      orderDetails.updatedAt = Date.now();

      // Save Order under User Node
      await db.ref(`store/orders/${userId}/${orderId}`).set(orderDetails);
      
      // Save Order under Global Node for Admin dashboard
      await db.ref(`store/orders_all/${orderId}`).set(orderDetails);

      // Save Payment Logs
      await db.ref(`store/payments/${orderId}`).set({
        paymentId: razorpay_payment_id,
        orderId: orderId,
        userId: userId,
        transactionId: razorpay_payment_id,
        amount: orderDetails.totalAmount,
        currency: 'INR',
        paymentMethod: orderDetails.paymentMethod || 'UPI',
        paymentStatus: 'Verified',
        paymentTime: Date.now(),
      });

      res.status(200).json({ status: 'success', message: 'Signature verified and order saved.' });
    } else {
      res.status(400).json({ status: 'failure', message: 'Signature verification failed.' });
    }
  } catch (error) {
    res.status(500).json({ status: 'error', error: error.message });
  }
});
