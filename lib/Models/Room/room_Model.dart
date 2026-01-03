class RoomModel {
  final int siteId;
  final String siteName;
  final int roomId;
  final int userId;
  final String roomName;
  final String imageUrl;
  final bool isActive;
  final int createdBy;
  final DateTime createdDate;
  final int updatedBy;
  final DateTime updatedDate;
  final bool isDefault;
  final int seqNo;
  final int deviceCount;

  RoomModel({
    required this.siteId,
    required this.siteName,
    required this.roomId,
    required this.userId,
    required this.roomName,
    required this.imageUrl,
    required this.isActive,
    required this.createdBy,
    required this.createdDate,
    required this.updatedBy,
    required this.updatedDate,
    required this.isDefault,
    required this.seqNo,
    required this.deviceCount,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      siteId: json['siteId'] ?? 0,
      siteName: json['siteName'] ?? "",
      roomId: json['roomId'] ?? 0,
      userId: json['userId'] ?? 0,
      roomName: json['roomName'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      isActive: json['isActive'] ?? false,
      createdBy: json['createdBy'] ?? 0,
      createdDate: json['createdDate'] != null
          ? DateTime.tryParse(json['createdDate']) ?? DateTime.now()
          : DateTime.now(),
      updatedBy: json['updatedBy'] ?? 0,
      updatedDate: json['updatedDate'] != null
          ? DateTime.tryParse(json['updatedDate']) ?? DateTime.now()
          : DateTime.now(),
      isDefault: json['isDefault'] ?? false,
      seqNo: json['seqNo'] ?? 0,
      deviceCount: json['deviceCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'siteId': siteId,
    'siteName': siteName,
    'roomId': roomId,
    'userId': userId,
    'roomName': roomName,
    'imageUrl': imageUrl,
    'isActive': isActive,
    'createdBy': createdBy,
    'createdDate': createdDate.toIso8601String(),
    'updatedBy': updatedBy,
    'updatedDate': updatedDate.toIso8601String(),
    'isDefault': isDefault,
    'seqNo': seqNo,
    'deviceCount': deviceCount,
  };
}
