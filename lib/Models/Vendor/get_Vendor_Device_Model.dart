class DeviceApprovalRoot {
  final String jsonId;
  final String userId;
  final List<DeviceApprovalData> data;

  DeviceApprovalRoot({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory DeviceApprovalRoot.fromJson(Map<String, dynamic> json) {
    return DeviceApprovalRoot(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List)
          .map((e) => DeviceApprovalData.fromJson(e))
          .toList(),
    );
  }
}

class DeviceApprovalData {
  final int deviceId;
  final String deviceName;
  final String model;
  final String manufacturer;
  final String version;
  final String datasheetURL;

  final String requestedDate;

  final DateTime? reviewedDate;
  final String reviewedBy;

  final DateTime? approvedDate;
  final String approvedBy;
  final String approvedKey;

  final DateTime? verifiedDate;
  final String verifiedBy;
  final String? verifiedKey;

  final int flag;
  final String status;

  final String rejectedDate;
  final String rejectedBy;

  final bool? readyToUse;
  final String remarks;
  final bool isActive;

  final AttachmentDetails? attachements;

  DeviceApprovalData({
    required this.deviceId,
    required this.deviceName,
    required this.model,
    required this.manufacturer,
    required this.version,
    required this.datasheetURL,
    required this.requestedDate,
    this.reviewedDate,
    required this.reviewedBy,
    this.approvedDate,
    required this.approvedBy,
    required this.approvedKey,
    this.verifiedDate,
    required this.verifiedBy,
    this.verifiedKey,
    required this.flag,
    required this.status,
    required this.rejectedDate,
    required this.rejectedBy,
    this.readyToUse,
    required this.remarks,
    required this.isActive,
    this.attachements,
  });

  factory DeviceApprovalData.fromJson(Map<String, dynamic> json) {
    return DeviceApprovalData(
      deviceId: json['DeviceId'],
      deviceName: json['DeviceName'],
      model: json['Model'],
      manufacturer: json['Manufacturer'],
      version: json['Version'],
      datasheetURL: json['DatasheetURL'],
      requestedDate: json['RequestedDate'],

      reviewedDate: json['ReviewedDate'] != null && json['ReviewedDate'] != ''
          ? DateTime.parse(json['ReviewedDate'])
          : null,
      reviewedBy: json['ReviewedBy'] ?? '',

      approvedDate: json['ApprovedDate'] != null && json['ApprovedDate'] != ''
          ? DateTime.parse(json['ApprovedDate'])
          : null,
      approvedBy: json['ApprovedBy'] ?? '',
      approvedKey: json['ApprovedKey'] ?? '',

      verifiedDate: json['VerifiedDate'] != null && json['VerifiedDate'] != ''
          ? DateTime.parse(json['VerifiedDate'])
          : null,
      verifiedBy: json['VerifiedBy'] ?? '',
      verifiedKey: json['VerifiedKey'],

      flag: json['Flag'],
      status: json['Status'],

      rejectedDate: json['RejectedDate'] ?? '',
      rejectedBy: json['RejectedBy'] ?? '',

      readyToUse: json['ReadytoUse'],
      remarks: json['Remarks'] ?? '',
      isActive: json['IsActive'] ?? false,

      attachements: json['Attachements'] != null
          ? AttachmentDetails.fromJson(json['Attachements'])
          : null,
    );
  }
}

class AttachmentDetails {
  final String fileName;
  final String fileURL;

  AttachmentDetails({
    required this.fileName,
    required this.fileURL,
  });

  factory AttachmentDetails.fromJson(Map<String, dynamic> json) {
    return AttachmentDetails(
      fileName: json['FileName'],
      fileURL: json['FileURL'],
    );
  }
}
