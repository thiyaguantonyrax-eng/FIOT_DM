class VendorProfileResponse {
  final String jsonId;
  final String userId;
  final VendorProfileData data;

  VendorProfileResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory VendorProfileResponse.fromJson(Map<String, dynamic> json) {
    return VendorProfileResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: VendorProfileData.fromJson(json['Data'] ?? {}),
    );
  }
}

class VendorProfileData {
  final int vendorId;
  final String vendorCode;
  final String vendorName;
  final String address;
  final String roleName;
  final String mobileNo;
  final String emailId;
  final String gstNo;
  final String pinCode;
  final String country;
  final VendorManufacturer manufacturer;
  final VendorShipping shipping;
  final VendorBankDetails bankDetails;
  final bool isActive;
  final String imageUrl;
  final String createdBy;
  final String createdDate;

  VendorProfileData({
    required this.vendorId,
    required this.vendorCode,
    required this.vendorName,
    required this.address,
    required this.roleName,
    required this.mobileNo,
    required this.emailId,
    required this.gstNo,
    required this.pinCode,
    required this.country,
    required this.manufacturer,
    required this.shipping,
    required this.bankDetails,
    required this.isActive,
    required this.imageUrl,
    required this.createdBy,
    required this.createdDate,
  });

  factory VendorProfileData.fromJson(Map<String, dynamic> json) {
    return VendorProfileData(
      vendorId: json['VendorId'] ?? 0,
      vendorCode: json['VendorCode'] ?? '',
      vendorName: json['VendorName'] ?? '',
      address: json['Address'] ?? '',
      roleName: json['RoleName'] ?? '',
      mobileNo: json['MobileNo'] ?? '',
      emailId: json['EmailId'] ?? '',
      gstNo: json['GSTNo'] ?? '',
      pinCode: json['PinCode'] ?? '',
      country: json['Country'] ?? '',
      manufacturer: VendorManufacturer.fromJson(json['Manufacturer'] ?? {}),
      shipping: VendorShipping.fromJson(json['Shipping'] ?? {}),
      bankDetails: VendorBankDetails.fromJson(json['BankDetails'] ?? {}),
      isActive: json['IsActive'] ?? false,
      imageUrl: json['ImageUrl'] ?? '',
      createdBy: json['Createdby'] ?? '',
      createdDate: json['CreatedDate'] ?? '',
    );
  }
}

class VendorManufacturer {
  final String name;
  final String address;
  final String phoneNo;

  VendorManufacturer({
    required this.name,
    required this.address,
    required this.phoneNo,
  });

  factory VendorManufacturer.fromJson(Map<String, dynamic> json) {
    return VendorManufacturer(
      name: json['Name'] ?? '',
      address: json['Address'] ?? '',
      phoneNo: json['PhoneNo'] ?? '',
    );
  }
}

class VendorShipping {
  final String name;
  final String address;
  final String phoneNo;

  VendorShipping({
    required this.name,
    required this.address,
    required this.phoneNo,
  });

  factory VendorShipping.fromJson(Map<String, dynamic> json) {
    return VendorShipping(
      name: json['Name'] ?? '',
      address: json['Address'] ?? '',
      phoneNo: json['PhoneNo'] ?? '',
    );
  }
}

class VendorBankDetails {
  final String bankName;
  final String branch;
  final String ifscCode;
  final String accountNo;
  final String accountType;
  final String upiId;

  VendorBankDetails({
    required this.bankName,
    required this.branch,
    required this.ifscCode,
    required this.accountNo,
    required this.accountType,
    required this.upiId,
  });

  factory VendorBankDetails.fromJson(Map<String, dynamic> json) {
    return VendorBankDetails(
      bankName: json['BankName'] ?? '',
      branch: json['Branch'] ?? '',
      ifscCode: json['IFSC_Code'] ?? '',
      accountNo: json['AccountNo'] ?? '',
      accountType: json['AccountType'] ?? '',
      upiId: json['UPI_ID'] ?? '',
    );
  }
}