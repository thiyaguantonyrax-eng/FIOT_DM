class GetSubscriptionResponse {
  String jsonId;
  String userId;
  List<SubscriptionData> data;

  GetSubscriptionResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory GetSubscriptionResponse.fromJson(Map<String, dynamic> json) {
    return GetSubscriptionResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>?)
          ?.map((e) => SubscriptionData.fromJson(e))
          .toList() ??
          [],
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

class SubscriptionData {
  String id;
  int userId;
  int edgeId;
  String orderId;
  int subscriptionId;
  String macAddress;
  int totalDataSize;
  int totalDataCount;
  String totalStorageSize;
  String deviceInterval;
  DateTime subscriptionDate;
  double subscriptionPrice;
  double consumingPrice;
  bool isTrial;
  bool isLastMonth;
  String folderURL;
  TotalNotification totalNotification;
  TotalConfig totalConfig;
  bool isActive;

  SubscriptionData({
    required this.id,
    required this.userId,
    required this.edgeId,
    required this.orderId,
    required this.subscriptionId,
    required this.macAddress,
    required this.totalDataSize,
    required this.totalDataCount,
    required this.totalStorageSize,
    required this.deviceInterval,
    required this.subscriptionDate,
    required this.subscriptionPrice,
    required this.consumingPrice,
    required this.isTrial,
    required this.isLastMonth,
    required this.folderURL,
    required this.totalNotification,
    required this.totalConfig,
    required this.isActive,
  });

  factory SubscriptionData.fromJson(Map<String, dynamic> json) {
    return SubscriptionData(
      id: json['id'] ?? '',
      userId: json['userId'] ?? 0,
      edgeId: json['edgeId'] ?? 0,
      orderId: json['orderId'] ?? '',
      subscriptionId: json['subscriptionId'] ?? 0,
      macAddress: json['macAddress'] ?? '',
      totalDataSize: json['totalDataSize'] ?? 0,
      totalDataCount: json['totalDataCount'] ?? 0,
      totalStorageSize: json['totalStorageSize'] ?? '0',
      deviceInterval: json['deviceInterval'] ?? '',
      subscriptionDate: DateTime.parse(json['subscriptionDate']),
      subscriptionPrice: (json['subscriptionPrice'] ?? 0).toDouble(),
      consumingPrice: (json['consumingPrice'] ?? 0).toDouble(),
      isTrial: json['isTrial'] ?? false,
      isLastMonth: json['isLastMonth'] ?? false,
      folderURL: json['folderURL'] ?? '',
      totalNotification:
      TotalNotification.fromJson(json['totalNotification'] ?? {}),
      totalConfig: TotalConfig.fromJson(json['totalConfig'] ?? {}),
      isActive: json['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'edgeId': edgeId,
      'orderId': orderId,
      'subscriptionId': subscriptionId,
      'macAddress': macAddress,
      'totalDataSize': totalDataSize,
      'totalDataCount': totalDataCount,
      'totalStorageSize': totalStorageSize,
      'deviceInterval': deviceInterval,
      'subscriptionDate': subscriptionDate.toIso8601String(),
      'subscriptionPrice': subscriptionPrice,
      'consumingPrice': consumingPrice,
      'isTrial': isTrial,
      'isLastMonth': isLastMonth,
      'folderURL': folderURL,
      'totalNotification': totalNotification.toJson(),
      'totalConfig': totalConfig.toJson(),
      'isActive': isActive,
    };
  }
}

class TotalNotification {
  int smsCount;
  int emailCount;
  int firebaseCount;

  TotalNotification({
    required this.smsCount,
    required this.emailCount,
    required this.firebaseCount,
  });

  factory TotalNotification.fromJson(Map<String, dynamic> json) {
    return TotalNotification(
      smsCount: json['smsCount'] ?? 0,
      emailCount: json['emailCount'] ?? 0,
      firebaseCount: json['firebaseCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'smsCount': smsCount,
      'emailCount': emailCount,
      'firebaseCount': firebaseCount,
    };
  }
}

class TotalConfig {
  int alertConfigCount;
  int siteCount;
  int roomCount;
  int userGroupCount;
  int memberCount;

  TotalConfig({
    required this.alertConfigCount,
    required this.siteCount,
    required this.roomCount,
    required this.userGroupCount,
    required this.memberCount,
  });

  factory TotalConfig.fromJson(Map<String, dynamic> json) {
    return TotalConfig(
      alertConfigCount: json['alertConfigCount'] ?? 0,
      siteCount: json['siteCount'] ?? 0,
      roomCount: json['roomCount'] ?? 0,
      userGroupCount: json['userGroupCount'] ?? 0,
      memberCount: json['memberCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'alertConfigCount': alertConfigCount,
      'siteCount': siteCount,
      'roomCount': roomCount,
      'userGroupCount': userGroupCount,
      'memberCount': memberCount,
    };
  }
}
