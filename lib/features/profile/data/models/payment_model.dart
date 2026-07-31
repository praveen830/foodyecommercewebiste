class PaymentModel {
  final String paymentId;
  final String orderId;
  final String userId;
  final String transactionId;
  final double amount;
  final String currency;
  final String paymentMethod;
  final String paymentStatus;
  final DateTime paymentTime;

  PaymentModel({
    required this.paymentId,
    required this.orderId,
    required this.userId,
    required this.transactionId,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.paymentTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'paymentId': paymentId,
      'orderId': orderId,
      'userId': userId,
      'transactionId': transactionId,
      'amount': amount,
      'currency': currency,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'paymentTime': paymentTime.millisecondsSinceEpoch,
    };
  }

  factory PaymentModel.fromMap(Map<dynamic, dynamic> map) {
    return PaymentModel(
      paymentId: map['paymentId'] ?? '',
      orderId: map['orderId'] ?? '',
      userId: map['userId'] ?? '',
      transactionId: map['transactionId'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      currency: map['currency'] ?? 'INR',
      paymentMethod: map['paymentMethod'] ?? '',
      paymentStatus: map['paymentStatus'] ?? '',
      paymentTime: map['paymentTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['paymentTime'] as int)
          : DateTime.now(),
    );
  }
}
