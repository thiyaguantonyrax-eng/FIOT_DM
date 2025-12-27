class AlertsTrendResponse {
  final String jsonId;
  final String userId;
  final List<AlertsTrendData> data;

  AlertsTrendResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory AlertsTrendResponse.fromJson(Map<String, dynamic> json) {
    return AlertsTrendResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>?)
          ?.map((e) => AlertsTrendData.fromJson(e))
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

class AlertsTrendData {
  final String month;
  final int lowPriorityCount;
  final int normalPriorityCount;
  final int highPriorityCount;

  AlertsTrendData({
    required this.month,
    required this.lowPriorityCount,
    required this.normalPriorityCount,
    required this.highPriorityCount,
  });

  factory AlertsTrendData.fromJson(Map<String, dynamic> json) {
    return AlertsTrendData(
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
