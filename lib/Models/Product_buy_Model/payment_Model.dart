class PaymentRequest {
  final double amount;
  final String currency;
  final String receipt;
  final PaymentNotes notes;

  PaymentRequest({
    required this.amount,
    required this.currency,
    required this.receipt,
    required this.notes,
  });

  factory PaymentRequest.fromJson(Map<String, dynamic> json) {
    return PaymentRequest(
      amount: (json['amount'] ?? 0).toDouble(),
      currency: json['currency'] ?? '',
      receipt: json['receipt'] ?? '',
      notes: PaymentNotes.fromJson(json['notes'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'currency': currency,
      'receipt': receipt,
      'notes': notes.toJson(),
    };
  }
}

class PaymentNotes {
  final String orderId;
  final String edgeId;
  final String plan;

  PaymentNotes({
    required this.orderId,
    required this.edgeId,
    required this.plan,
  });

  factory PaymentNotes.fromJson(Map<String, dynamic> json) {
    return PaymentNotes(
      orderId: json['orderId'] ?? '',
      edgeId: json['edgeId'] ?? '',
      plan: json['plan'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'edgeId': edgeId,
      'plan': plan,
    };
  }
}
