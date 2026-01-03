class EngineerResponse {
  final String jsonId;
  final String userId;
  final List<EngineerAll> data;

  EngineerResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory EngineerResponse.fromJson(Map<String, dynamic> json) {
    return EngineerResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>?)
          ?.map((e) => EngineerAll.fromJson(e as Map<String, dynamic>))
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

class EngineerAll {
  final int engineerId;
  final String engineerName;
  final String password;
  final String roleName;
  final String mobileNo;
  final String emailId;
  final bool isActive;
  final bool isOtpSent;
  final String imageUrl;
  final List<int> groups;
  final String mobileKey;

  EngineerAll({
    required this.engineerId,
    required this.engineerName,
    required this.password,
    required this.roleName,
    required this.mobileNo,
    required this.emailId,
    required this.isActive,
    required this.isOtpSent,
    required this.imageUrl,
    required this.groups,
    required this.mobileKey,
  });

  factory EngineerAll.fromJson(Map<String, dynamic> json) {
    return EngineerAll(
      engineerId: json['EngineerId'] ?? 0,
      engineerName: json['EngineerName'] ?? '',
      password: json['Password'] ?? '',
      roleName: json['RoleName'] ?? '',
      mobileNo: json['MobileNo'] ?? '',
      emailId: json['EmailId'] ?? '',
      isActive: json['IsActive'] ?? false,
      isOtpSent: json['IsOtpSent'] ?? false,
      imageUrl: json['ImageUrl'] ?? '',
      groups: (json['Groups'] as List?)?.map((e) => e as int).toList() ?? [],
      mobileKey: json['MobileKey'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'EngineerId': engineerId,
      'EngineerName': engineerName,
      'Password': password,
      'RoleName': roleName,
      'MobileNo': mobileNo,
      'EmailId': emailId,
      'IsActive': isActive,
      'IsOtpSent': isOtpSent,
      'ImageUrl': imageUrl,
      'Groups': groups,
      'MobileKey': mobileKey,
    };
  }
}
