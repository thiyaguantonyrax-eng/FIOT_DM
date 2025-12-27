class SystemIntegratorPost {
  final int integratorId;
  final String integratorName;
  final String mobileNo;
  final String emailId;
  final String imageUrl;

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

  SystemIntegratorPost({
    required this.integratorId,
    required this.integratorName,
    required this.mobileNo,
    required this.emailId,
    required this.imageUrl,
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
  });

  /// 🔹 JSON → Model
  factory SystemIntegratorPost.fromJson(Map<String, dynamic> json) {
    return SystemIntegratorPost(
      integratorId: json['IntegratorId'] ?? 0,
      integratorName: json['IntegratorName'] ?? '',
      mobileNo: json['MobileNo'] ?? '',
      emailId: json['EmailId'] ?? '',
      imageUrl: json['ImageUrl'] ?? '',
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
    );
  }

  /// 🔹 Model → JSON (POST Payload)
  Map<String, dynamic> toJson() {
    return {
      "IntegratorId": integratorId,
      "IntegratorName": integratorName,
      "MobileNo": mobileNo,
      "EmailId": emailId,
      "ImageUrl": imageUrl,
      "CompanyName": companyName,
      "BrandName": brandName,
      "ContactPerson": contactPerson,
      "AlternativeMobile": alternativeMobile,
      "GSTIN": gstin,
      "AadharNo": aadharNo,
      "PAN": pan,
      "WebSite": webSite,
      "LogoUrl": logoUrl,
      "AddressDetails": addressDetails.toJson(),
      "BankDetails": bankDetails.toJson(),
      "License": license.toJson(),
      "MobileKey": mobileKey,
      "CreatedBy": createdBy,
      "CreatedDate": createdDate.toIso8601String(),
      "IsActive": isActive,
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
      address: json['Address'] ?? '',
      city: json['City'] ?? '',
      state: json['State'] ?? '',
      country: json['Country'] ?? '',
      pinCode: json['PinCode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "Address": address,
      "City": city,
      "State": state,
      "Country": country,
      "PinCode": pinCode,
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
      bankName: json['BankName'] ?? '',
      branch: json['Branch'] ?? '',
      ifscCode: json['IFSC_Code'] ?? '',
      accountNo: json['AccountNo'] ?? '',
      upiId: json['UPI_ID'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "BankName": bankName,
      "Branch": branch,
      "IFSC_Code": ifscCode,
      "AccountNo": accountNo,
      "UPI_ID": upiId,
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
      licenseDate: DateTime.parse(json['LicenseDate']),
      renewDate: DateTime.parse(json['RenewDate']),
      expiryDate: DateTime.parse(json['ExpiryDate']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "LicenseDate": licenseDate.toIso8601String(),
      "RenewDate": renewDate.toIso8601String(),
      "ExpiryDate": expiryDate.toIso8601String(),
    };
  }

}
