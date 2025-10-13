class DashboardSummaryResponse {
  final String jsonId;
  final String userId;
  final DashboardSummary data;

  DashboardSummaryResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory DashboardSummaryResponse.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: DashboardSummary.fromJson(json['Data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'JsonId': jsonId,
      'UserId': userId,
      'Data': data.toJson(),
    };
  }
}

class DashboardSummary {
  final int customerCount;
  final int deviceCount;
  final int alertCount;
  final int subsCount;
  final int? subsExpiry;

  DashboardSummary({
    required this.customerCount,
    required this.deviceCount,
    required this.alertCount,
    required this.subsCount,
    this.subsExpiry,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      customerCount: json['customerCount'] ?? 0,
      deviceCount: json['deviceCount'] ?? 0,
      alertCount: json['alertCount'] ?? 0,
      subsCount: json['subsCount'] ?? 0,
      subsExpiry: json['subsExpiryCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerCount': customerCount,
      'deviceCount': deviceCount,
      'alertCount': alertCount,
      'subsCount': subsCount,
      'subsExpiryCount': subsExpiry,
    };
  }
}
