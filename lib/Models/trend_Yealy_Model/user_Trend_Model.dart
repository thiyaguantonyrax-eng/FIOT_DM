class UserTrendChartResponse {
  final String jsonId;
  final String userId;
  final List<UserTrendData> data;

  UserTrendChartResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory UserTrendChartResponse.fromJson(Map<String, dynamic> json) {
    return UserTrendChartResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>?)
          ?.map((e) => UserTrendData.fromJson(e))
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

class UserTrendData {
  final String month;
  final int userCount;

  UserTrendData({
    required this.month,
    required this.userCount,
  });

  factory UserTrendData.fromJson(Map<String, dynamic> json) {
    return UserTrendData(
      month: json['month'] ?? '',
      userCount: json['userCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'userCount': userCount,
  };
}
