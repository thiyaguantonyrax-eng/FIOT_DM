class SubscriptionTrendResponse {
  final String jsonId;
  final String userId;
  final List<SubscriptionTrendData> data;

  SubscriptionTrendResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory SubscriptionTrendResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionTrendResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>?)
          ?.map((e) => SubscriptionTrendData.fromJson(e))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'JsonId': jsonId,
    'UserId': userId,
    'Data': data.map((e) => e.toJson()).toList(),
  };
}

class SubscriptionTrendData {
  final String month;
  final int newCount;
  final int expiryCount;
  final int renewCount;

  SubscriptionTrendData({
    required this.month,
    required this.newCount,
    required this.expiryCount,
    required this.renewCount,
  });

  factory SubscriptionTrendData.fromJson(Map<String, dynamic> json) {
    // Handle extra spaces in keys safely
    return SubscriptionTrendData(
      month: json['month'] ?? '',
      newCount: json['NewCount'] ??
          json['NewCount '] ??
          json['newCount'] ??
          0,
      expiryCount: json['ExpiryCount'] ??
          json['ExpiryCount '] ??
          json['expiryCount'] ??
          0,
      renewCount: json['RenewCount'] ??
          json['RenewCount '] ??
          json['renewCount'] ??
          0,
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'NewCount': newCount,
    'ExpiryCount': expiryCount,
    'RenewCount': renewCount,
  };
}
