class UserResponse {
  String jsonId;
  String userId;
  List<UserData> data;

  UserResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    return UserResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>?)
          ?.map((e) => UserData.fromJson(e))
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

class UserData {
  int userId;
  String userName;
  String password;
  String mobileNo;
  String emailId;
  bool isActive;
  bool isOtpSent;
  String imageUrl;
  List<int> groups;
  String mobileKey;
  String mobileModel;

  UserData({
    required this.userId,
    required this.userName,
    required this.password,
    required this.mobileNo,
    required this.emailId,
    required this.isActive,
    required this.isOtpSent,
    required this.imageUrl,
    required this.groups,
    required this.mobileKey,
    required this.mobileModel,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      userId: json['UserId'] ?? 0,
      userName: json['UserName'] ?? '',
      password: json['Password'] ?? '',
      mobileNo: json['MobileNo'] ?? '',
      emailId: json['EmailId'] ?? '',
      isActive: json['IsActive'] ?? false,
      isOtpSent: json['IsOtpSent'] ?? false,
      imageUrl: json['ImageUrl'] ?? '',
      groups: (json['Groups'] as List<dynamic>?)
          ?.map((e) => e as int)
          .toList() ??
          [],
      mobileKey: json['MobileKey'] ?? '',
      mobileModel: json['MobileModel'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'UserId': userId,
      'UserName': userName,
      'Password': password,
      'MobileNo': mobileNo,
      'EmailId': emailId,
      'IsActive': isActive,
      'IsOtpSent': isOtpSent,
      'ImageUrl': imageUrl,
      'Groups': groups,
      'MobileKey': mobileKey,
      'MobileModel': mobileModel,
    };
  }
}
