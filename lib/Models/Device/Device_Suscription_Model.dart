import 'dart:convert';

class EdgeSubscriptionModel {
  final int edgeId;
  final double price;
  final double tax;
  final double platformFee;
  final int subscriptionId;
  final bool isActive;
  final List<SubscriptionPlan> subscription;

  EdgeSubscriptionModel({
    required this.edgeId,
    required this.price,
    required this.tax,
    required this.platformFee,
    required this.subscriptionId,
    required this.isActive,
    required this.subscription,
  });

  factory EdgeSubscriptionModel.fromJson(Map<String, dynamic> json) {
    return EdgeSubscriptionModel(
      edgeId: json['EdgeId'] ?? 0,
      price: (json['Price'] as num?)?.toDouble() ?? 0.0,
      tax: (json['Tax'] as num?)?.toDouble() ?? 0.0,
      platformFee: (json['PlatformFee'] as num?)?.toDouble() ?? 0.0,
      subscriptionId: json['SubscriptionId'] ?? 0,
      isActive: json['IsActive'] ?? false,
      subscription: (json['Subscription'] as List<dynamic>? ?? [])
          .map((e) => SubscriptionPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// **IMPORTANT**: This is what you must send to API
  Map<String, dynamic> toJson() {
    return {
      "EdgeId": edgeId,
      "Price": price,
      "Tax": tax,
      "PlatformFee": platformFee,
      "SubscriptionId": subscriptionId,
      "IsActive": isActive,
      "Subscription": subscription.map((e) => e.toJson()).toList(),
    };
  }

  @override
  String toString() => jsonEncode(toJson());
}

class SubscriptionPlan {
  final int id;
  final double subscriptionCost;
  final int deviceInterval;

  SubscriptionPlan({
    required this.id,
    required this.subscriptionCost,
    required this.deviceInterval,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['Id'] ?? 0,
      subscriptionCost: (json['SubscriptionCost'] as num?)?.toDouble() ?? 0.0,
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
