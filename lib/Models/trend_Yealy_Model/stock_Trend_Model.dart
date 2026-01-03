class DeviceCountTrendResponse {
  final String jsonId;
  final String userId;
  final List<DeviceCountTrendData> data;

  DeviceCountTrendResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory DeviceCountTrendResponse.fromJson(Map<String, dynamic> json) {
    return DeviceCountTrendResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>?)
          ?.map((e) => DeviceCountTrendData.fromJson(e))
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

class DeviceCountTrendData {
  final String month;
  final int deviceCount;

  DeviceCountTrendData({
    required this.month,
    required this.deviceCount,
  });

  factory DeviceCountTrendData.fromJson(Map<String, dynamic> json) {
    return DeviceCountTrendData(
      month: json['month'] ?? '',
      deviceCount: json['deviceCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'deviceCount': deviceCount,
  };
}
