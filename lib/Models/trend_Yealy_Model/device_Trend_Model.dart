class DeviceTrendResponse {
  final String jsonId;
  final String userId;
  final List<DeviceTrendData> data;

  DeviceTrendResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory DeviceTrendResponse.fromJson(Map<String, dynamic> json) {
    return DeviceTrendResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>?)
          ?.map((e) => DeviceTrendData.fromJson(e))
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

class DeviceTrendData {
  final String month;
  final int newCount;
  final int purchaseCount;

  DeviceTrendData({
    required this.month,
    required this.newCount,
    required this.purchaseCount,
  });

  factory DeviceTrendData.fromJson(Map<String, dynamic> json) {
    return DeviceTrendData(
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
