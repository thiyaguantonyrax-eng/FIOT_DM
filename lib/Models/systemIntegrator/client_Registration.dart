class UserRequest {
  final int userId;
  final String userName;
  final String password;
  final String mobileNo;
  final String emailId;
  final bool isActive;

  UserRequest({
    required this.userId,
    required this.userName,
    required this.password,
    required this.mobileNo,
    required this.emailId,
    required this.isActive,
  });

  factory UserRequest.fromJson(Map<String, dynamic> json) {
    return UserRequest(
      userId: json['UserId'] ?? 0,
      userName: json['UserName'] ?? '',
      password: json['Password'] ?? '',
      mobileNo: json['MobileNo'] ?? '',
      emailId: json['EmailId'] ?? '',
      isActive: json['IsActive'] ?? false,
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
    };
  }
}
