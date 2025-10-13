class UserModelRegis {
  final int userId;
  final String userName;
  final String password;
  final String mobileNo;
  final String emailId;
  final String imageUrl;
  final bool isActive;
  final bool isOtpSent;
  final List<int> groups;

  UserModelRegis({
    required this.userId,
    required this.userName,
    required this.password,
    required this.mobileNo,
    required this.emailId,
    required this.imageUrl,
    required this.isActive,
    required this.isOtpSent,
    required this.groups,
  });

  factory UserModelRegis.fromJson(Map<String, dynamic> json) {
    return UserModelRegis(
      userId: json['UserId'] ?? 0,
      userName: json['UserName'] ?? '',
      password: json['Password'] ?? '',
      mobileNo: json['MobileNo'] ?? '',
      emailId: json['EmailId'] ?? '',
      imageUrl: json['ImageUrl'] ?? '',
      isActive: json['IsActive'] ?? false,
      isOtpSent: json['IsOtpSent'] ?? false,
      groups: (json['Groups'] as List<dynamic>?)?.map((e) => e as int).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'UserId': userId,
      'UserName': userName,
      'Password': password,
      'MobileNo': mobileNo,
      'EmailId': emailId,
      'ImageUrl': imageUrl,
      'IsActive': isActive,
      'IsOtpSent': isOtpSent,
      'Groups': groups,
    };
  }
}
