// models/vendor_dashboard_models.dart

class VendorDashboardResponse {
  final String jsonId;
  final String userId;
  final VendorDashboardData data;

  VendorDashboardResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory VendorDashboardResponse.fromJson(Map<String, dynamic> json) {
    return VendorDashboardResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: VendorDashboardData.fromJson(json['Data'] ?? {}),
    );
  }
}

class VendorDashboardData {
  final RegisteredDevices registeredDevices;
  final OrderSummary orderSummary;
  final List<StockSummary> stockSummary;
  final List<DeviceRegistrationStatus> deviceRegistrationStatus;
  final List<StockOverview> stockOverview;
  final List<ActiveSubscription> activeSubscriptions;
  final List<SubscriptionHistory> subscriptionsHistory;
  final List<RecentOrder> recentOrders;
  final List<DeviceStatus> deviceStatuses;

  VendorDashboardData({
    required this.registeredDevices,
    required this.orderSummary,
    required this.stockSummary,
    required this.deviceRegistrationStatus,
    required this.stockOverview,
    required this.activeSubscriptions,
    required this.subscriptionsHistory,
    required this.recentOrders,
    required this.deviceStatuses,
  });

  factory VendorDashboardData.fromJson(Map<String, dynamic> json) {
    return VendorDashboardData(
      registeredDevices: RegisteredDevices.fromJson(json['registeredDevices'] ?? {}),
      orderSummary: OrderSummary.fromJson(json['orderSummary'] ?? {}),
      stockSummary: (json['stockSummary'] as List?)
          ?.map((e) => StockSummary.fromJson(e))
          .toList() ??
          [],
      deviceRegistrationStatus: (json['deviceRegistrationStatus'] as List?)
          ?.map((e) => DeviceRegistrationStatus.fromJson(e))
          .toList() ??
          [],
      stockOverview: (json['stockOverview'] as List?)
          ?.map((e) => StockOverview.fromJson(e))
          .toList() ??
          [],
      activeSubscriptions: (json['activeSubscriptions'] as List?)
          ?.map((e) => ActiveSubscription.fromJson(e))
          .toList() ??
          [],
      subscriptionsHistory: (json['subscriptionsHistory'] as List?)
          ?.map((e) => SubscriptionHistory.fromJson(e))
          .toList() ??
          [],
      recentOrders: (json['recentOrders'] as List?)
          ?.map((e) => RecentOrder.fromJson(e))
          .toList() ??
          [],
      deviceStatuses: (json['deviceStatuses'] as List?)
          ?.map((e) => DeviceStatus.fromJson(e))
          .toList() ??
          [],
    );
  }
}

class RegisteredDevices {
  final int totalDevices;
  final int pending;
  final int approved;
  final int rejected;

  RegisteredDevices({
    required this.totalDevices,
    required this.pending,
    required this.approved,
    required this.rejected,
  });

  factory RegisteredDevices.fromJson(Map<String, dynamic> json) {
    return RegisteredDevices(
      totalDevices: json['totalDevices'] ?? 0,
      pending: json['pending'] ?? 0,
      approved: json['approved'] ?? 0,
      rejected: json['rejected'] ?? 0,
    );
  }
}

class OrderSummary {
  final int totalRevenue;
  final int inProgress;
  final int delivered;
  final int cancelled;

  OrderSummary({
    required this.totalRevenue,
    required this.inProgress,
    required this.delivered,
    required this.cancelled,
  });

  factory OrderSummary.fromJson(Map<String, dynamic> json) {
    return OrderSummary(
      totalRevenue: json['totalRevenue'] ?? 0,
      inProgress: json['inProgress'] ?? 0,
      delivered: json['delivered'] ?? 0,
      cancelled: json['cancelled'] ?? 0,
    );
  }
}

class StockSummary {
  final String month;
  final int totalInStock;
  final int available;
  final int lowStock;
  final int outOfStock;

  StockSummary({
    required this.month,
    required this.totalInStock,
    required this.available,
    required this.lowStock,
    required this.outOfStock,
  });

  factory StockSummary.fromJson(Map<String, dynamic> json) {
    return StockSummary(
      month: json['month'] ?? '',
      totalInStock: json['totalInStock'] ?? 0,
      available: json['available'] ?? 0,
      lowStock: json['lowStock'] ?? 0,
      outOfStock: json['outOfStock'] ?? 0,
    );
  }
}

class DeviceRegistrationStatus {
  final String month;
  final int pending;
  final int approved;
  final int rejected;

  DeviceRegistrationStatus({
    required this.month,
    required this.pending,
    required this.approved,
    required this.rejected,
  });

  factory DeviceRegistrationStatus.fromJson(Map<String, dynamic> json) {
    return DeviceRegistrationStatus(
      month: json['month'] ?? '',
      pending: json['pending'] ?? 0,
      approved: json['approved'] ?? 0,
      rejected: json['rejected'] ?? 0,
    );
  }
}

class StockOverview {
  final String? name;
  final int? value;

  StockOverview({this.name, this.value});

  factory StockOverview.fromJson(Map<String, dynamic> json) {
    return StockOverview(
      name: json['name'],
      value: json['value'],
    );
  }
}

class ActiveSubscription {
  final String month;
  final int active;
  final int renew;
  final int expiry;

  ActiveSubscription({
    required this.month,
    required this.active,
    required this.renew,
    required this.expiry,
  });

  factory ActiveSubscription.fromJson(Map<String, dynamic> json) {
    return ActiveSubscription(
      month: json['month'] ?? '',
      active: json['active'] ?? 0,
      renew: json['renew'] ?? 0,
      expiry: json['expiry'] ?? 0,
    );
  }
}

class SubscriptionHistory {
  final String month;
  final int count;

  SubscriptionHistory({
    required this.month,
    required this.count,
  });

  factory SubscriptionHistory.fromJson(Map<String, dynamic> json) {
    return SubscriptionHistory(
      month: json['month'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}

class RecentOrder {
  final String orderNo;
  final String productName;
  final int quantity;
  final String status;

  RecentOrder({
    required this.orderNo,
    required this.productName,
    required this.quantity,
    required this.status,
  });

  factory RecentOrder.fromJson(Map<String, dynamic> json) {
    return RecentOrder(
      orderNo: json['orderNo'] ?? '',
      productName: json['productName'] ?? '',
      quantity: json['quantity'] ?? 0,
      status: json['status'] ?? '',
    );
  }
}

class DeviceStatus {
  final int userId;
  final String deviceName;
  final String modelNo;
  final String macId;
  final String status;

  DeviceStatus({
    required this.userId,
    required this.deviceName,
    required this.modelNo,
    required this.macId,
    required this.status,
  });

  factory DeviceStatus.fromJson(Map<String, dynamic> json) {
    return DeviceStatus(
      userId: json['userId'] ?? 0,
      deviceName: json['deviceName'] ?? '',
      modelNo: json['modelNo'] ?? '',
      macId: json['macId'] ?? '',
      status: json['status'] ?? '',
    );
  }
}