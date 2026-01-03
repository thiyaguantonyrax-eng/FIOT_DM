class RoleBasedDashboardResponse {
  final String jsonId;
  final String userId;
  final DashboardData data;

  RoleBasedDashboardResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory RoleBasedDashboardResponse.fromJson(Map<String, dynamic> json) {
    return RoleBasedDashboardResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: DashboardData.fromJson(json['Data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
    'JsonId': jsonId,
    'UserId': userId,
    'Data': data.toJson(),
  };
}

class DashboardData {
  final SubscriptionCount subscriptionCount;
  final DeviceCount deviceCount;
  final UserCount userCount;
  final AlertsCount alertsCount;
  final DeviceHealthCount deviceHealthCount;
  final PaymentCount paymentCount;
  final StockCount stockCount;
  final List<SubscriptionTrend> subscriptionTrend;
  final List<DeviceTrend> deviceTrend;
  final List<UserTrend> userTrend;
  final List<AlertsTrend> alertsTrend;
  final List<StockTrend> stockTrend;

  DashboardData({
    required this.subscriptionCount,
    required this.deviceCount,
    required this.userCount,
    required this.alertsCount,
    required this.deviceHealthCount,
    required this.paymentCount,
    required this.stockCount,
    required this.subscriptionTrend,
    required this.deviceTrend,
    required this.userTrend,
    required this.alertsTrend,
    required this.stockTrend,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      subscriptionCount: SubscriptionCount.fromJson(json['_SubscriptionCount'] ?? {}),
      deviceCount: DeviceCount.fromJson(json['_DeviceCount'] ?? {}),
      userCount: UserCount.fromJson(json['_UserCount'] ?? {}),
      alertsCount: AlertsCount.fromJson(json['_AlertsCount'] ?? {}),
      deviceHealthCount: DeviceHealthCount.fromJson(json['_DeviceHealthCount'] ?? {}),
      paymentCount: PaymentCount.fromJson(json['_PaymentCount'] ?? {}),
      stockCount: StockCount.fromJson(json['_StockCount'] ?? {}),
      subscriptionTrend: (json['_SubscriptionTrend'] as List? ?? [])
          .map((e) => SubscriptionTrend.fromJson(e))
          .toList(),
      deviceTrend: (json['_DeviceTrend'] as List? ?? [])
          .map((e) => DeviceTrend.fromJson(e))
          .toList(),
      userTrend: (json['_UserTrend'] as List? ?? [])
          .map((e) => UserTrend.fromJson(e))
          .toList(),
      alertsTrend: (json['_AlertsTrend'] as List? ?? [])
          .map((e) => AlertsTrend.fromJson(e))
          .toList(),
      stockTrend: (json['_StockTrend'] as List? ?? [])
          .map((e) => StockTrend.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    '_SubscriptionCount': subscriptionCount.toJson(),
    '_DeviceCount': deviceCount.toJson(),
    '_UserCount': userCount.toJson(),
    '_AlertsCount': alertsCount.toJson(),
    '_DeviceHealthCount': deviceHealthCount.toJson(),
    '_PaymentCount': paymentCount.toJson(),
    '_StockCount': stockCount.toJson(),
    '_SubscriptionTrend': subscriptionTrend.map((e) => e.toJson()).toList(),
    '_DeviceTrend': deviceTrend.map((e) => e.toJson()).toList(),
    '_UserTrend': userTrend.map((e) => e.toJson()).toList(),
    '_AlertsTrend': alertsTrend.map((e) => e.toJson()).toList(),
    '_StockTrend': stockTrend.map((e) => e.toJson()).toList(),
  };
}

class SubscriptionCount {
  final int newCount;
  final int expiryCount;
  final int renewCount;

  SubscriptionCount({
    required this.newCount,
    required this.expiryCount,
    required this.renewCount,
  });

  factory SubscriptionCount.fromJson(Map<String, dynamic> json) {
    return SubscriptionCount(
      newCount: json['newCount'] ?? 0,
      expiryCount: json['expiryCount'] ?? 0,
      renewCount: json['renewCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'newCount': newCount,
    'expiryCount': expiryCount,
    'renewCount': renewCount,
  };
}

class DeviceCount {
  final int newCount;
  final int purchaseCount;

  DeviceCount({
    required this.newCount,
    required this.purchaseCount,
  });

  factory DeviceCount.fromJson(Map<String, dynamic> json) {
    return DeviceCount(
      newCount: json['newCount'] ?? 0,
      purchaseCount: json['purchaseCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'newCount': newCount,
    'purchaseCount': purchaseCount,
  };
}

class UserCount {
  final int newUserCount;
  final int integratorCount;
  final int vendorCount;
  final int engineerCount;

  UserCount({
    required this.newUserCount,
    required this.integratorCount,
    required this.vendorCount,
    required this.engineerCount,
  });

  factory UserCount.fromJson(Map<String, dynamic> json) {
    return UserCount(
      newUserCount: json['newUserCount'] ?? 0,
      integratorCount: json['integratorCount'] ?? 0,
      vendorCount: json['vendorCount'] ?? 0,
      engineerCount: json['engineerCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'newUserCount': newUserCount,
    'integratorCount': integratorCount,
    'vendorCount': vendorCount,
    'engineerCount': engineerCount,
  };
}

class AlertsCount {
  final int lowPriorityCount;
  final int normalPriorityCount;
  final int highPriorityCount;

  AlertsCount({
    required this.lowPriorityCount,
    required this.normalPriorityCount,
    required this.highPriorityCount,
  });

  factory AlertsCount.fromJson(Map<String, dynamic> json) {
    return AlertsCount(
      lowPriorityCount: json['lowPriorityCount'] ?? 0,
      normalPriorityCount: json['normalPriorityCount'] ?? 0,
      highPriorityCount: json['highPriorityCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'lowPriorityCount': lowPriorityCount,
    'normalPriorityCount': normalPriorityCount,
    'highPriorityCount': highPriorityCount,
  };
}

class DeviceHealthCount {
  final int onlineCount;
  final int offlilneCount;

  DeviceHealthCount({
    required this.onlineCount,
    required this.offlilneCount,
  });

  factory DeviceHealthCount.fromJson(Map<String, dynamic> json) {
    return DeviceHealthCount(
      onlineCount: json['onlineCount'] ?? 0,
      offlilneCount: json['offlilneCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'onlineCount': onlineCount,
    'offlilneCount': offlilneCount,
  };
}

class PaymentCount {
  final int weeklyCount;
  final int monthlyCount;
  final int yearlyCount;

  PaymentCount({
    required this.weeklyCount,
    required this.monthlyCount,
    required this.yearlyCount,
  });

  factory PaymentCount.fromJson(Map<String, dynamic> json) {
    return PaymentCount(
      weeklyCount: json['weeklyTotal'] ?? 0,
      monthlyCount: json['monthlyTotal'] ?? 0,
      yearlyCount: json['yearlyTotal'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'weeklyTotal': weeklyCount,
    'monthlyTotal': monthlyCount,
    'yearlyTotal': yearlyCount,
  };
}

class StockCount {
  final int deviceCount;

  StockCount({required this.deviceCount});

  factory StockCount.fromJson(Map<String, dynamic> json) {
    return StockCount(
      deviceCount: json['deviceCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'deviceCount': deviceCount};

}

class SubscriptionTrend {
  final String month;
  final int newCount;
  final int expiryCount;
  final int renewCount;

  SubscriptionTrend({
    required this.month,
    required this.newCount,
    required this.expiryCount,
    required this.renewCount,
  });

  factory SubscriptionTrend.fromJson(Map<String, dynamic> json) {
    return SubscriptionTrend(
      month: json['month'] ?? '',
      newCount: json['newCount'] ?? 0,
      expiryCount: json['expiryCount'] ?? 0,
      renewCount: json['renewCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'newCount': newCount,
    'expiryCount': expiryCount,
    'renewCount': renewCount,
  };
}

class DeviceTrend {
  final String month;
  final int newCount;
  final int purchaseCount;

  DeviceTrend({
    required this.month,
    required this.newCount,
    required this.purchaseCount,
  });

  factory DeviceTrend.fromJson(Map<String, dynamic> json) {
    return DeviceTrend(
      month: json['month'] ?? '',
      newCount: json['newCount'] ?? 0,
      purchaseCount: json['purchaseCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'newCount': newCount,
    'purchaseCount': purchaseCount,
  };
}

class UserTrend {
  final String month;
  final int newUserCount;

  UserTrend({
    required this.month,
    required this.newUserCount,
  });

  factory UserTrend.fromJson(Map<String, dynamic> json) {
    return UserTrend(
      month: json['month'] ?? '',
      newUserCount: json['userCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'userCount': newUserCount,
  };
}

class AlertsTrend {
  final String month;
  final int lowPriorityCount;
  final int normalPriorityCount;
  final int highPriorityCount;

  AlertsTrend({
    required this.month,
    required this.lowPriorityCount,
    required this.normalPriorityCount,
    required this.highPriorityCount,
  });

  factory AlertsTrend.fromJson(Map<String, dynamic> json) {
    return AlertsTrend(
      month: json['month'] ?? '',
      lowPriorityCount: json['lowPriorityCount'] ?? 0,
      normalPriorityCount: json['normalPriorityCount'] ?? 0,
      highPriorityCount: json['highPriorityCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'lowPriorityCount': lowPriorityCount,
    'normalPriorityCount': normalPriorityCount,
    'highPriorityCount': highPriorityCount,
  };
}

class StockTrend {
  final String month;
  final int deviceCount;

  StockTrend({
    required this.month,
    required this.deviceCount,
  });

  factory StockTrend.fromJson(Map<String, dynamic> json) {
    return StockTrend(
      month: json['month'] ?? '',
      deviceCount: json['deviceCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'deviceCount': deviceCount,
  };
}
