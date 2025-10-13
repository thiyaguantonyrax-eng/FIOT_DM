class SiteModel {
  final int siteId;
  final String siteName;
  final String imageUrl;
  final String latitude;
  final String longtitude;
  final bool isActive;
  final int createdBy;
  final DateTime createdDate;
  final int updatedBy;
  final DateTime updatedDate;
  final bool isDefault;
  final int seqNo;
  final int deviceCount;
  final int roomCount;
  final SiteAddress siteAddress;

  SiteModel({
    required this.siteId,
    required this.siteName,
    required this.imageUrl,
    required this.latitude,
    required this.longtitude,
    required this.isActive,
    required this.createdBy,
    required this.createdDate,
    required this.updatedBy,
    required this.updatedDate,
    required this.isDefault,
    required this.seqNo,
    required this.deviceCount,
    required this.roomCount,
    required this.siteAddress,
  });

  factory SiteModel.fromJson(Map<String, dynamic> json) {
    return SiteModel(
      siteId: json['siteId'] ?? 0,
      siteName: json['siteName'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      latitude: json['latitude'] ?? '',
      longtitude: json['longtitude'] ?? '',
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
      roomCount: json['roomCount'] ?? 0,
      siteAddress: json['siteAddress'] != null
          ? SiteAddress.fromJson(json['siteAddress'])
          : SiteAddress(
          blockNo: "",
          appartment: "",
          district: "",
          state: "",
          pincode: ""
      ), // Fallback if null
    );
  }

  Map<String, dynamic> toJson() => {
    'siteId': siteId,
    'siteName': siteName,
    'imageUrl': imageUrl,
    'latitude': latitude,
    'longtitude': longtitude,
    'isActive': isActive,
    'createdBy': createdBy,
    'createdDate': createdDate.toIso8601String(),
    'updatedBy': updatedBy,
    'updatedDate': updatedDate.toIso8601String(),
    'isDefault': isDefault,
    'seqNo': seqNo,
    'deviceCount': deviceCount,
    'roomCount': roomCount,
    'siteAddress': siteAddress.toJson(),
  };
}

class SiteAddress {
  final String blockNo;
  final String appartment;
  final String district;
  final String state;
  final String pincode;

  SiteAddress({
    required this.blockNo,
    required this.appartment,
    required this.district,
    required this.state,
    required this.pincode,
  });

  factory SiteAddress.fromJson(Map<String, dynamic> json) {
    return SiteAddress(
      blockNo: json['blockNo'] ?? '',
      appartment: json['appartment'] ?? '',
      district: json['district'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'blockNo': blockNo,
    'appartment': appartment,
    'district': district,
    'state': state,
    'pincode': pincode,
  };
}
