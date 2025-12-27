class VendorDeviceRegistration {
  String? deviceId;
  String? deviceName;
  String? model;
  String? manufacturing;
  String? version;
  String? dataSheetUrl;
  String? requestedDate;
  String? reviewedDate;
  String? reviewedBy;
  String? approvedDate;
  String? approvedBy;
  String? verifiedDate;
  String? verifiedBy;
  String? status;
  String? rejectedDate;
  String? rejectedBy;
  String? remarks;
  bool? isActive;

  List<DeviceAttachment>? attachments;

  VendorDeviceRegistration({
    this.deviceId,
    this.deviceName,
    this.model,
    this.manufacturing,
    this.version,
    this.dataSheetUrl,
    this.requestedDate,
    this.reviewedDate,
    this.reviewedBy,
    this.approvedDate,
    this.approvedBy,
    this.verifiedDate,
    this.verifiedBy,
    this.status,
    this.rejectedDate,
    this.rejectedBy,
    this.remarks,
    this.isActive,
    this.attachments,
  });

  factory VendorDeviceRegistration.fromJson(Map<String, dynamic> json) {
    return VendorDeviceRegistration(
      deviceId: json['DeviceId'],
      deviceName: json['DeviceName'],
      model: json['Model'],
      manufacturing: json['Manufacturing'],
      version: json['Version'],
      dataSheetUrl: json['DataSheetURL'],
      requestedDate: json['RequestedDate'],
      reviewedDate: json['ReviewedDate'],
      reviewedBy: json['ReviewedBy'],
      approvedDate: json['ApprovedDate'],
      approvedBy: json['ApprovedBy'],
      verifiedDate: json['VerifiedDate'],
      verifiedBy: json['VerifiedBy'],
      status: json['Status'],
      rejectedDate: json['RejectedDate'],
      rejectedBy: json['RejectedBy'],
      remarks: json['Remarks'],
      isActive: json['IsActive'],
      attachments: json['Attachments'] != null
          ? (json['Attachments'] as List)
          .map((e) => DeviceAttachment.fromJson(e))
          .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "DeviceId": deviceId,
      "DeviceName": deviceName,
      "Model": model,
      "Manufacturing": manufacturing,
      "Version": version,
      "DataSheetURL": dataSheetUrl,
      "RequestedDate": requestedDate,
      "ReviewedDate": reviewedDate,
      "ReviewedBy": reviewedBy,
      "ApprovedDate": approvedDate,
      "ApprovedBy": approvedBy,
      "VerifiedDate": verifiedDate,
      "VerifiedBy": verifiedBy,
      "Status": status,
      "RejectedDate": rejectedDate,
      "RejectedBy": rejectedBy,
      "Remarks": remarks,
      "IsActive": isActive,
      "Attachments": attachments?.map((e) => e.toJson()).toList(),
    };
  }
}


class DeviceAttachment {
  String? fileName;
  String? fileUrl;

  DeviceAttachment({
    this.fileName,
    this.fileUrl,
  });

  factory DeviceAttachment.fromJson(Map<String, dynamic> json) {
    return DeviceAttachment(
      fileName: json['Filename'],
      fileUrl: json['FileURL'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "Filename": fileName,
      "FileURL": fileUrl,
    };
  }
}
