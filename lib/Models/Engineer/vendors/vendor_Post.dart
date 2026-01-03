class VendorRootModel {
  String? jsonId;
  String? userId;
  List<VendorPostModel>? data;

  VendorRootModel({
    this.jsonId,
    this.userId,
    this.data,
  });

  factory VendorRootModel.fromJson(Map<String, dynamic> json) {
    return VendorRootModel(
      jsonId: json['JsonId'],
      userId: json['UserId'],
      data: json['Data'] == null
          ? []
          : List<VendorPostModel>.from(
        json['Data'].map((x) => VendorPostModel.fromJson(x)),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "JsonId": jsonId,
      "UserId": userId,
      "Data": data?.map((x) => x.toJson()).toList(),
    };
  }
}

// ---------------- Vendor Data ----------------

class VendorPostModel {
  int? vendorId;
  String? vendorCode;
  String? vendorName;
  String? address;
  String? roleName;
  String? mobileNo;
  String? emailId;
  String? gstNo;
  String? pinCode;
  String? country;

  Manufacturer? manufacturer;
  Shipping? shipping;
  BankDetails? bankDetails;

  bool? isActive;
  String? imageUrl;
  String? createdBy;
  String? createdDate;

  VendorPostModel({
    this.vendorId,
    this.vendorCode,
    this.vendorName,
    this.address,
    this.roleName,
    this.mobileNo,
    this.emailId,
    this.gstNo,
    this.pinCode,
    this.country,
    this.manufacturer,
    this.shipping,
    this.bankDetails,
    this.isActive,
    this.imageUrl,
    this.createdBy,
    this.createdDate,
  });

  factory VendorPostModel.fromJson(Map<String, dynamic> json) {
    return VendorPostModel(
      vendorId: json['VendorId'],
      vendorCode: json['VendorCode'],
      vendorName: json['VendorName'],
      address: json['Address'],
      roleName: json['RoleName'],
      mobileNo: json['MobileNo'],
      emailId: json['EmailId'],
      gstNo: json['GSTNo'],
      pinCode: json['PinCode'],
      country: json['Country'],
      manufacturer: json['Manufacturer'] != null
          ? Manufacturer.fromJson(json['Manufacturer'])
          : null,
      shipping: json['Shipping'] != null
          ? Shipping.fromJson(json['Shipping'])
          : null,
      bankDetails: json['BankDetails'] != null
          ? BankDetails.fromJson(json['BankDetails'])
          : null,
      isActive: json['IsActive'],
      imageUrl: json['ImageUrl'],
      createdBy: json['Createdby'],
      createdDate: json['CreatedDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "VendorId": vendorId,
      "VendorCode": vendorCode,
      "VendorName": vendorName,
      "Address": address,
      "RoleName": roleName,
      "MobileNo": mobileNo,
      "EmailId": emailId,
      "GSTNo": gstNo,
      "PinCode": pinCode,
      "Country": country,
      "Manufacturer": manufacturer?.toJson(),
      "Shipping": shipping?.toJson(),
      "BankDetails": bankDetails?.toJson(),
      "IsActive": isActive,
      "ImageUrl": imageUrl,
      "Createdby": createdBy,
      "CreatedDate": createdDate,
    };
  }
}

// ---------------- Manufacturer ----------------

class Manufacturer {
  String? name;
  String? address;
  String? phoneNo;

  Manufacturer({this.name, this.address, this.phoneNo});

  factory Manufacturer.fromJson(Map<String, dynamic> json) {
    return Manufacturer(
      name: json['Name'],
      address: json['Address'],
      phoneNo: json['PhoneNo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "Name": name,
      "Address": address,
      "PhoneNo": phoneNo,
    };
  }
}

// ---------------- Shipping ----------------

class Shipping {
  String? name;
  String? address;
  String? phoneNo;

  Shipping({this.name, this.address, this.phoneNo});

  factory Shipping.fromJson(Map<String, dynamic> json) {
    return Shipping(
      name: json['Name'],
      address: json['Address'],
      phoneNo: json['PhoneNo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "Name": name,
      "Address": address,
      "PhoneNo": phoneNo,
    };
  }
}

// ---------------- Bank Details ----------------

class BankDetails {
  String? bankName;
  String? branch;
  String? ifscCode;
  String? accountNo;
  String? accountType;
  String? upiId;

  BankDetails({
    this.bankName,
    this.branch,
    this.ifscCode,
    this.accountNo,
    this.accountType,
    this.upiId,
  });

  factory BankDetails.fromJson(Map<String, dynamic> json) {
    return BankDetails(
      bankName: json['BankName'],
      branch: json['Branch'],
      ifscCode: json['IFSC_Code'],
      accountNo: json['AccountNo'],
      accountType: json['AccountType'],
      upiId: json['UPI_ID'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "BankName": bankName,
      "Branch": branch,
      "IFSC_Code": ifscCode,
      "AccountNo": accountNo,
      "AccountType": accountType,
      "UPI_ID": upiId,
    };
  }
}
