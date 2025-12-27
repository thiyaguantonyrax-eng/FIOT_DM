class SubscriptionRoot {
  final String jsonId;
  final String userId;
  final SubscriptionData1 data;

  SubscriptionRoot({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory SubscriptionRoot.fromJson(Map<String, dynamic> json) {
    return SubscriptionRoot(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: SubscriptionData1.fromJson(json['Data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "JsonId": jsonId,
      "UserId": userId,
      "Data": data.toJson(),
    };
  }
}

class SubscriptionData1 {
  final int edgeId;
  final double price;
  final double tax;
  final double platformFee;
  final List<SubscriptionPlan1> subscription;
  final int subscriptionId;
  final bool isActive;

  SubscriptionData1({
    required this.edgeId,
    required this.price,
    required this.tax,
    required this.platformFee,
    required this.subscription,
    required this.subscriptionId,
    required this.isActive,
  });

  factory SubscriptionData1.fromJson(Map<String, dynamic> json) {
    return SubscriptionData1(
      edgeId: json['EdgeId'] ?? 0,
      price: (json['Price'] ?? 0).toDouble(),
      tax: (json['Tax'] ?? 0).toDouble(),
      platformFee: (json['PlatformFee'] ?? 0).toDouble(),
      subscription: (json['Subscription'] as List<dynamic>? ?? [])
          .map((item) => SubscriptionPlan1.fromJson(item))
          .toList(),
      subscriptionId: json['SubscriptionId'] ?? 0,
      isActive: json['IsActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "EdgeId": edgeId,
      "Price": price,
      "Tax": tax,
      "PlatformFee": platformFee,
      "Subscription": subscription.map((e) => e.toJson()).toList(),
      "SubscriptionId": subscriptionId,
      "IsActive": isActive,
    };
  }
}

class SubscriptionPlan1 {
  final int id;
  final double subscriptionCost;
  final int deviceInterval;

  SubscriptionPlan1({
    required this.id,
    required this.subscriptionCost,
    required this.deviceInterval,
  });

  factory SubscriptionPlan1.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan1(
      id: json['Id'] ?? 0,
      subscriptionCost: (json['SubscriptionCost'] ?? 0).toDouble(),
      deviceInterval: json['DeviceInterval'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "Id": id,
      "SubscriptionCost": subscriptionCost,
      "DeviceInterval": deviceInterval,
    };
  }
}
