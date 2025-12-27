class SystemIntegratorListResponse {
  final String jsonId;
  final String? userId;
  final List<SystemIntegratorModel> data;

  SystemIntegratorListResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory SystemIntegratorListResponse.fromJson(Map<String, dynamic> json) {
    return SystemIntegratorListResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'],
      data: (json['Data'] as List? ?? [])
          .map((e) => SystemIntegratorModel.fromJson(e))
          .toList(),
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


class SystemIntegratorModel {
  final int integratorId;
  final String integratorName;
  final String mobileNo;
  final String emailId;
  final String imageUrl;
  final String password;
  final String roleName;

  final String companyName;
  final String brandName;
  final String contactPerson;
  final String alternativeMobile;
  final String gstin;
  final String aadharNo;
  final String pan;
  final String webSite;
  final String logoUrl;

  final AddressDetails addressDetails;
  final BankDetails bankDetails;
  final LicenseDetails license;

  final List<String> mobileKey;

  final String createdBy;
  final DateTime createdDate;
  final bool isActive;
  final bool isOtpSent;

  final List<dynamic> clients; // keep dynamic unless structure is known

  SystemIntegratorModel({
    required this.integratorId,
    required this.integratorName,
    required this.mobileNo,
    required this.emailId,
    required this.imageUrl,
    required this.password,
    required this.roleName,
    required this.companyName,
    required this.brandName,
    required this.contactPerson,
    required this.alternativeMobile,
    required this.gstin,
    required this.aadharNo,
    required this.pan,
    required this.webSite,
    required this.logoUrl,
    required this.addressDetails,
    required this.bankDetails,
    required this.license,
    required this.mobileKey,
    required this.createdBy,
    required this.createdDate,
    required this.isActive,
    required this.isOtpSent,
    required this.clients,
  });

  factory SystemIntegratorModel.fromJson(Map<String, dynamic> json) {
    return SystemIntegratorModel(
      integratorId: json['IntegratorId'] ?? 0,
      integratorName: json['IntegratorName'] ?? '',
      mobileNo: json['MobileNo'] ?? '',
      emailId: json['EmailId'] ?? '',
      imageUrl: json['ImageUrl'] ?? '',
      password: json['Password'] ?? '',
      roleName: json['RoleName'] ?? '',
      companyName: json['CompanyName'] ?? '',
      brandName: json['BrandName'] ?? '',
      contactPerson: json['ContactPerson'] ?? '',
      alternativeMobile: json['AlternativeMobile'] ?? '',
      gstin: json['GSTIN'] ?? '',
      aadharNo: json['AadharNo'] ?? '',
      pan: json['PAN'] ?? '',
      webSite: json['WebSite'] ?? '',
      logoUrl: json['LogoUrl'] ?? '',
      addressDetails:
      AddressDetails.fromJson(json['AddressDetails'] ?? {}),
      bankDetails: BankDetails.fromJson(json['BankDetails'] ?? {}),
      license: LicenseDetails.fromJson(json['License'] ?? {}),
      mobileKey: List<String>.from(json['MobileKey'] ?? []),
      createdBy: json['CreatedBy'] ?? '',
      createdDate: DateTime.parse(json['CreatedDate']),
      isActive: json['IsActive'] ?? false,
      isOtpSent: json['IsOtpSent'] ?? false,
      clients: json['Clients'] ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'IntegratorId': integratorId,
      'IntegratorName': integratorName,
      'MobileNo': mobileNo,
      'EmailId': emailId,
      'ImageUrl': imageUrl,
      'Password': password,
      'RoleName': roleName,
      'CompanyName': companyName,
      'BrandName': brandName,
      'ContactPerson': contactPerson,
      'AlternativeMobile': alternativeMobile,
      'GSTIN': gstin,
      'AadharNo': aadharNo,
      'PAN': pan,
      'WebSite': webSite,
      'LogoUrl': logoUrl,
      'AddressDetails': addressDetails.toJson(),
      'BankDetails': bankDetails.toJson(),
      'License': license.toJson(),
      'MobileKey': mobileKey,
      'CreatedBy': createdBy,
      'CreatedDate': createdDate.toIso8601String(),
      'IsActive': isActive,
      'IsOtpSent': isOtpSent,
      'Clients': clients,
    };
  }
}

class AddressDetails {
  final String address;
  final String city;
  final String state;
  final String country;
  final String pinCode;

  AddressDetails({
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.pinCode,
  });

  factory AddressDetails.fromJson(Map<String, dynamic> json) {
    return AddressDetails(
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      pinCode: json['pinCode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'pinCode': pinCode,
    };
  }
}

class BankDetails {
  final String bankName;
  final String branch;
  final String ifscCode;
  final String accountNo;
  final String upiId;

  BankDetails({
    required this.bankName,
    required this.branch,
    required this.ifscCode,
    required this.accountNo,
    required this.upiId,
  });

  factory BankDetails.fromJson(Map<String, dynamic> json) {
    return BankDetails(
      bankName: json['bankName'] ?? '',
      branch: json['branch'] ?? '',
      ifscCode: json['ifsC_Code'] ?? '',
      accountNo: json['accountNo'] ?? '',
      upiId: json['upI_ID'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bankName': bankName,
      'branch': branch,
      'ifsC_Code': ifscCode,
      'accountNo': accountNo,
      'upI_ID': upiId,
    };
  }
}

class LicenseDetails {
  final DateTime licenseDate;
  final DateTime renewDate;
  final DateTime expiryDate;

  LicenseDetails({
    required this.licenseDate,
    required this.renewDate,
    required this.expiryDate,
  });

  factory LicenseDetails.fromJson(Map<String, dynamic> json) {
    return LicenseDetails(
      licenseDate: DateTime.parse(json['licenseDate']),
      renewDate: DateTime.parse(json['renewDate']),
      expiryDate: DateTime.parse(json['expiryDate']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'licenseDate': licenseDate.toIso8601String(),
      'renewDate': renewDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
    };
  }
}
