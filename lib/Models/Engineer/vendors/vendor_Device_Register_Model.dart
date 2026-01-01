// vendor_Device_Register_Model.dart
// ✅ CORRECTED to match your API specification

class VendorDeviceRegistration {
  int? deviceId;
  String? deviceName;
  String? model;
  String? manufacturer; // Changed from 'manufacturing' to 'manufacturer'
  String? version;
  String? datasheetURL; // Changed from 'dataSheetUrl'
  int? requestBy;
  String? requestedDate;
  String? reviewedDate;
  String? reviewedBy;
  String? approvedDate;
  String? approvedBy;
  String? approvedKey;
  String? verifiedDate;
  String? verifiedBy;
  String? verifiedKey;
  int? flag;
  String? status;
  String? rejectedDate;
  String? rejectedBy;
  ReadyToUse? readytoUse;
  String? remarks;
  bool? isActive;
  Attachments? attachements; // Note: API uses 'Attachements' (with typo)

  VendorDeviceRegistration({
    this.deviceId,
    this.deviceName,
    this.model,
    this.manufacturer,
    this.version,
    this.datasheetURL,
    this.requestBy,
    this.requestedDate,
    this.reviewedDate,
    this.reviewedBy,
    this.approvedDate,
    this.approvedBy,
    this.approvedKey,
    this.verifiedDate,
    this.verifiedBy,
    this.verifiedKey,
    this.flag,
    this.status,
    this.rejectedDate,
    this.rejectedBy,
    this.readytoUse,
    this.remarks,
    this.isActive,
    this.attachements,
  });

  factory VendorDeviceRegistration.fromJson(Map<String, dynamic> json) {
    return VendorDeviceRegistration(
      deviceId: json['DeviceId'],
      deviceName: json['DeviceName'],
      model: json['Model'],
      manufacturer: json['Manufacturer'],
      version: json['Version'],
      datasheetURL: json['DatasheetURL'],
      requestBy: json['RequestBy'],
      requestedDate: json['RequestedDate'],
      reviewedDate: json['ReviewedDate'],
      reviewedBy: json['ReviewedBy'],
      approvedDate: json['ApprovedDate'],
      approvedBy: json['ApprovedBy'],
      approvedKey: json['ApprovedKey'],
      verifiedDate: json['VerifiedDate'],
      verifiedBy: json['VerifiedBy'],
      verifiedKey: json['VerifiedKey'],
      flag: json['Flag'],
      status: json['Status'],
      rejectedDate: json['RejectedDate'],
      rejectedBy: json['RejectedBy'],
      readytoUse: json['ReadytoUse'] != null
          ? ReadyToUse.fromJson(json['ReadytoUse'])
          : null,
      remarks: json['Remarks'],
      isActive: json['IsActive'],
      attachements: json['Attachements'] != null
          ? Attachments.fromJson(json['Attachements'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "DeviceId": deviceId ?? 0,
      "DeviceName": deviceName ?? "",
      "Model": model ?? "",
      "Manufacturer": manufacturer ?? "",
      "Version": version ?? "",
      "DatasheetURL": datasheetURL ?? "",
      "RequestBy": requestBy ?? 0,
      "RequestedDate": requestedDate ?? DateTime.now().toIso8601String(),
      "ReviewedDate": reviewedDate ?? "",
      "ReviewedBy": reviewedBy ?? "",
      "ApprovedDate": approvedDate ?? "",
      "ApprovedBy": approvedBy ?? "",
      "ApprovedKey": approvedKey ?? "",
      "VerifiedDate": verifiedDate ?? "",
      "VerifiedBy": verifiedBy ?? "",
      "VerifiedKey": verifiedKey ?? "",
      "Flag": flag ?? 0,
      "Status": status ?? "Pending",
      "RejectedDate": rejectedDate ?? "",
      "RejectedBy": rejectedBy ?? "",
      "ReadytoUse": readytoUse?.toJson() ?? {
        "Date": "",
        "Flag": 0,
      },
      "Remarks": remarks ?? "",
      "IsActive": isActive ?? true,
      "Attachements": attachements?.toJson() ?? {
        "FileName": "",
        "FileURL": "",
      },
    };
  }
}

class ReadyToUse {
  String? date;
  int? flag;

  ReadyToUse({
    this.date,
    this.flag,
  });

  factory ReadyToUse.fromJson(Map<String, dynamic> json) {
    return ReadyToUse(
      date: json['Date'],
      flag: json['Flag'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "Date": date ?? "",
      "Flag": flag ?? 0,
    };
  }
}

class Attachments {
  String? fileName;
  String? fileURL;

  Attachments({
    this.fileName,
    this.fileURL,
  });

  factory Attachments.fromJson(Map<String, dynamic> json) {
    return Attachments(
      fileName: json['FileName'],
      fileURL: json['FileURL'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "FileName": fileName ?? "",
      "FileURL": fileURL ?? "",
    };
  }
}