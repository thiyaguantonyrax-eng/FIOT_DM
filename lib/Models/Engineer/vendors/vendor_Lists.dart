class VendorResponse {
  final String jsonId;
  final String userId;
  final List<VendorData> data;

  const VendorResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory VendorResponse.fromJson(Map<String, dynamic> json) {
    return VendorResponse(
      jsonId: json['JsonId']?.toString() ?? '',
      userId: json['UserId']?.toString() ?? '',
      data: (json['Data'] as List<dynamic>? ?? [])
          .map((e) => VendorData.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'JsonId': jsonId,
    'UserId': userId,
    'Data': data.map((e) => e.toJson()).toList(),
  };

}

class VendorData {
  final int vendorId;
  final String vendorName;
  final String password;
  final String roleName;
  final String mobileNo;
  final String emailId;
  final bool isActive;
  final bool isOtpSent;
  final String imageUrl;
  final String assignedBy;
  final String mobileKey;

  const VendorData({
    required this.vendorId,
    required this.vendorName,
    required this.password,
    required this.roleName,
    required this.mobileNo,
    required this.emailId,
    required this.isActive,
    required this.isOtpSent,
    required this.imageUrl,
    required this.assignedBy,
    required this.mobileKey,
  });

  factory VendorData.fromJson(Map<String, dynamic> json) {
    return VendorData(
      vendorId: json['VendorId'] ?? 0,
      vendorName: json['VendorName'] ?? '',
      password: json['Password'] ?? '',
      roleName: json['RoleName'] ?? '',
      mobileNo: json['MobileNo'] ?? '',
      emailId: json['EmailId'] ?? '',
      isActive: json['IsActive'] ?? false,
      isOtpSent: json['IsOtpSent'] ?? false,
      imageUrl: json['ImageUrl'] ?? '',
      assignedBy: json['AssignedBy']?.toString() ?? '',
      mobileKey: json['MobileKey'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'VendorId': vendorId,
    'VendorName': vendorName,
    'Password': password,
    'RoleName': roleName,
    'MobileNo': mobileNo,
    'EmailId': emailId,
    'IsActive': isActive,
    'IsOtpSent': isOtpSent,
    'ImageUrl': imageUrl,
    'AssignedBy': assignedBy,
    'MobileKey': mobileKey,
  };
}
