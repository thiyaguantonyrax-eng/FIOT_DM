class GetDeviceEventModel {
  String jsonId;
  String userId;
  List<EventData> data;

  GetDeviceEventModel({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory GetDeviceEventModel.fromJson(Map<String, dynamic> json) {
    return GetDeviceEventModel(
      jsonId: json["JsonId"] ?? "",
      userId: json["UserId"] ?? "",
      data: (json["Data"] as List<dynamic>?)
          ?.map((e) => EventData.fromJson(e))
          .toList() ??
          [],
    );
  }
}

class EventData {
  int userId;
  int memberId;
  int deviceId;
  String eventName;
  String eventType;
  String remarks;
  String eventDate;
  bool isActive;

  EventData({
    required this.userId,
    required this.memberId,
    required this.deviceId,
    required this.eventName,
    required this.eventType,
    required this.remarks,
    required this.eventDate,
    required this.isActive,
  });

  factory EventData.fromJson(Map<String, dynamic> json) {
    return EventData(
      userId: json["UserId"] ?? 0,
      memberId: json["MemberId"] ?? 0,
      deviceId: json["DeviceId"] ?? 0,
      eventName: json["EventName"] ?? "",
      eventType: json["EventType"] ?? "",
      remarks: json["Remarks"] ?? "",
      eventDate: json["EventDate"] ?? "",
      isActive: json["IsActive"] ?? false,
    );
  }
}
