class AlertResponse {
  final String jsonId;
  final String userId;
  final List<AlertData> data;

  AlertResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory AlertResponse.fromJson(Map<String, dynamic> json) {
    return AlertResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>? ?? [])
          .map((e) => AlertData.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'JsonId': jsonId,
      'UserId': userId,
      'Data': data.map((e) => e.toJson()).toList(),
    };
  }
}

class AlertData {
  final int alertId;
  final int userId;
  final int deviceId;
  final String alertName;
  final int configId;
  final String value;
  final String setValue;
  final String historic;
  final String setUnit;
  final String priority;
  final String type;
  final String date;
  final String time;
  final bool isActive;

  AlertData({
    required this.alertId,
    required this.userId,
    required this.deviceId,
    required this.alertName,
    required this.configId,
    required this.value,
    required this.setValue,
    required this.historic,
    required this.setUnit,
    required this.priority,
    required this.type,
    required this.date,
    required this.time,
    required this.isActive,
  });

  factory AlertData.fromJson(Map<String, dynamic> json) {
    return AlertData(
      alertId: json['AlertId'] ?? 0,
      userId: json['UserId'] ?? 0,
      deviceId: json['DeviceId'] ?? 0,
      alertName: json['AlertName'] ?? '',
      configId: json['ConfigID'] ?? 0,
      value: json['Value'] ?? '',
      setValue: json['SetValue'] ?? '',
      historic: json['Historic'] ?? '',
      setUnit: json['SetUnit'] ?? '',
      priority: json['Priority'] ?? '',
      type: json['Type'] ?? '',
      date: json['Date'] ?? '',
      time: json['Time'] ?? '',
      isActive: json['IsActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'AlertId': alertId,
      'UserId': userId,
      'DeviceId': deviceId,
      'AlertName': alertName,
      'ConfigID': configId,
      'Value': value,
      'SetValue': setValue,
      'Historic': historic,
      'SetUnit': setUnit,
      'Priority': priority,
      'Type': type,
      'Date': date,
      'Time': time,
      'IsActive': isActive,
    };
  }
}
