class ApplianceResponse {
  final String jsonId;
  final String userId;
  final List<ApplianceModel> data;

  ApplianceResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory ApplianceResponse.fromJson(Map<String, dynamic> json) {
    return ApplianceResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>? ?? [])
          .map((e) => ApplianceModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "JsonId": jsonId,
      "UserId": userId,
      "Data": data.map((e) => e.toJson()).toList(),
    };
  }
}

class ApplianceModel {
  final int applianceId;
  final String applianceName;
  final String category;
  final String type;
  final List<ApplianceStatus> status;
  final bool isActive;

  ApplianceModel({
    required this.applianceId,
    required this.applianceName,
    required this.category,
    required this.type,
    required this.status,
    required this.isActive,
  });

  factory ApplianceModel.fromJson(Map<String, dynamic> json) {
    return ApplianceModel(
      applianceId: json['applianceId'] ?? 0,
      applianceName: json['applianceName'] ?? '',
      category: json['category'] ?? '',
      type: json['type'] ?? '',
      status: (json['status'] as List<dynamic>? ?? [])
          .map((e) => ApplianceStatus.fromJson(e))
          .toList(),
      isActive: json['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "applianceId": applianceId,
      "applianceName": applianceName,
      "category": category,
      "type": type,
      "status": status.map((e) => e.toJson()).toList(),
      "isActive": isActive,
    };
  }
}

class ApplianceStatus {
  final int statusId;
  final String statusName;
  final String image;
  final bool isActive;

  ApplianceStatus({
    required this.statusId,
    required this.statusName,
    required this.image,
    required this.isActive,
  });

  factory ApplianceStatus.fromJson(Map<String, dynamic> json) {
    return ApplianceStatus(
      statusId: json['statusId'] ?? 0,
      statusName: json['statusName'] ?? '',
      image: json['image'] ?? '',
      isActive: json['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "statusId": statusId,
      "statusName": statusName,
      "image": image,
      "isActive": isActive,
    };
  }
}
