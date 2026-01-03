class GetSystemIntegResponse {

  String jsonId;
  String userId;
  List<IntegratorData> data;

  GetSystemIntegResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory GetSystemIntegResponse.fromJson(Map<String, dynamic> json) {
    return GetSystemIntegResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>?)
          ?.map((e) => IntegratorData.fromJson(e))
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

class IntegratorData {

  int integratorId;
  String integratorName;
  String password;
  String roleName;
  String mobileNo;
  String emailId;
  bool isActive;
  bool isOtpSent;
  String imageUrl;
  String mobileKey;
  List<ClientData> clients;

  IntegratorData({
    required this.integratorId,
    required this.integratorName,
    required this.password,
    required this.roleName,
    required this.mobileNo,
    required this.emailId,
    required this.isActive,
    required this.isOtpSent,
    required this.imageUrl,
    required this.mobileKey,
    required this.clients,
  });

  factory IntegratorData.fromJson(Map<String, dynamic> json) {
    return IntegratorData(
      integratorId: json['IntegratorId'] ?? 0,
      integratorName: json['IntegratorName'] ?? '',
      password: json['Password'] ?? '',
      roleName: json['RoleName'] ?? '',
      mobileNo: json['MobileNo'] ?? '',
      emailId: json['EmailId'] ?? '',
      isActive: json['IsActive'] ?? false,
      isOtpSent: json['IsOtpSent'] ?? false,
      imageUrl: json['ImageUrl'] ?? '',
      mobileKey: json['MobileKey'] ?? '',
      clients: (json['Clients'] as List<dynamic>?)?.map((e) => ClientData.fromJson(e)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson(){
    return {
      'IntegratorId': integratorId,
      'IntegratorName': integratorName,
      'Password': password,
      'RoleName': roleName,
      'MobileNo': mobileNo,
      'EmailId': emailId,
      'IsActive': isActive,
      'IsOtpSent': isOtpSent,
      'ImageUrl': imageUrl,
      'MobileKey': mobileKey,
      'Clients': clients.map((e) => e.toJson()).toList(),
    };
  }

}

class ClientData {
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

  ClientData({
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

  factory ClientData.fromJson(Map<String, dynamic> json) {
    return ClientData(
      userId: json['UserId'] ?? 0,
      userName: json['UserName'] ?? '',
      password: json['Password'] ?? '',
      mobileNo: json['MobileNo'] ?? '',
      emailId: json['EmailId'] ?? '',
      isActive: json['IsActive'] ?? false,
      isOtpSent: json['IsOtpSent'] ?? false,
      imageUrl: json['ImageUrl'] ?? '',
      groups: (json['Groups'] as List<dynamic>?)?.map((e) => e as int).toList() ?? [],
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
