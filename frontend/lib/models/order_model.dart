class OrderRequest {
  final String customerName;
  final int totalPreviousOrders;
  final int previousReturns;
  final int orderAmountPkr;
  final String addressText;
  final int cityTier;

  OrderRequest({
    required this.customerName,
    required this.totalPreviousOrders,
    required this.previousReturns,
    required this.orderAmountPkr,
    required this.addressText,
    required this.cityTier,
  });

  // Automatically counts words in the address for the ML model
  int get addressLengthWords {
    final words = addressText.trim().split(RegExp(r'\s+'));
    return addressText.trim().isEmpty ? 0 : words.length;
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_name': customerName,
      'total_previous_orders': totalPreviousOrders,
      'previous_returns': previousReturns,
      'order_amount_pkr': orderAmountPkr,
      'address_text': addressText,
      'address_length_words': addressLengthWords,
      'city_tier': cityTier,
    };
  }
}

class RiskPredictionResponse {
  final String status;
  final int orderId;
  final bool isHighRisk;
  final bool isAddressComplete;
  final String message;

  RiskPredictionResponse({
    required this.status,
    required this.orderId,
    required this.isHighRisk,
    required this.isAddressComplete,
    required this.message,
  });

  factory RiskPredictionResponse.fromJson(Map<String, dynamic> json) {
    return RiskPredictionResponse(
      status: json['status'] ?? 'error',
      orderId: json['order_id'] ?? 0,
      isHighRisk: json['is_high_risk'] ?? false,
      isAddressComplete: json['is_address_complete'] ?? false,
      message: json['message'] ?? '',
    );
  }
}