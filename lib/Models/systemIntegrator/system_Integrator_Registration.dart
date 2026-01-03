class Integrator {
  final int integratorId;
  final String integratorName;
  final String password;
  final String roleName;
  final String mobileNo;
  final String emailId;
  final bool isActive;
  final bool isOtpSent;
  final String imageUrl;
  final String Createdby;
  final List<int> groups;
  final String mobileKey;

  Integrator({
    required this.integratorId,
    required this.integratorName,
    required this.password,
    required this.roleName,
    required this.mobileNo,
    required this.emailId,
    required this.isActive,
    required this.isOtpSent,
    required this.imageUrl,
    required this.Createdby,
    required this.groups,
    required this.mobileKey,
  });

  factory Integrator.fromJson(Map<String, dynamic> json) {
    return Integrator(
      integratorId: json['IntegratorId'] ?? 0,
      integratorName: json['IntegratorName'] ?? '',
      password: json['Password'] ?? '',
      roleName: json['RoleName'] ?? '',
      mobileNo: json['MobileNo'] ?? '',
      emailId: json['EmailId'] ?? '',
      isActive: json['IsActive'] ?? false,
      isOtpSent: json['IsOtpSent'] ?? false,
      imageUrl: json['ImageUrl'] ?? '',
      Createdby: json['Createdby'] ?? '',
      groups: (json['Groups'] as List<dynamic>?)?.map((e) => e as int).toList() ?? [],
      mobileKey: json['MobileKey'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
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
      'Createdby': Createdby,
      'Groups': groups,
      'MobileKey': mobileKey,
    };
  }
}
