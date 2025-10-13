class DeviceResponse {
  final String? jsonId;
  final String? userId;
  final List<DeviceData>? data;

  DeviceResponse({this.jsonId, this.userId, this.data});

  factory DeviceResponse.fromJson(Map<String, dynamic> json) {
    return DeviceResponse(
      jsonId: json['JsonId'] as String?,
      userId: json['UserId'] as String?,
      data: (json['Data'] as List<dynamic>?)
          ?.map((e) => DeviceData.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'JsonId': jsonId,
      'UserId': userId,
      'Data': data?.map((e) => e.toJson()).toList(),
    };
  }
}

class DeviceData {
  final int? deviceId;
  final String? deviceName;
  final String? siteName;
  final String? roomName;
  final String? edgeId;
  final int? userId;
  final int? siteId;
  final int? roomId;
  final String? productName;
  final String? productCode;
  final String? manufactureDate;
  final String? lastOTAdate;
  final String? firmwareVersion;
  final String? macId;
  final String? ipAddress;
  final String? serialNo;
  final bool? isLive;
  final bool? isActive;
  final bool? inDashboard;
  final List<SensorData>? sensors;
  final String? createdBy;
  final String? createdDate;
  final String? img;

  DeviceData({
    this.deviceId,
    this.deviceName,
    this.siteName,
    this.roomName,
    this.edgeId,
    this.userId,
    this.siteId,
    this.roomId,
    this.productName,
    this.productCode,
    this.manufactureDate,
    this.lastOTAdate,
    this.firmwareVersion,
    this.macId,
    this.ipAddress,
    this.serialNo,
    this.isLive,
    this.isActive,
    this.inDashboard,
    this.sensors,
    this.createdBy,
    this.createdDate,
    this.img,
  });

  factory DeviceData.fromJson(Map<String, dynamic> json) {
    return DeviceData(
      deviceId: json['DeviceId'] as int?,
      deviceName: json['DeviceName'] as String?,
      siteName: json['SiteName'] as String?,
      roomName: json['RoomName'] as String?,
      edgeId: json['EdgeId'] as String?,
      userId: json['UserId'] as int?,
      siteId: json['SiteId'] as int?,
      roomId: json['RoomId'] as int?,
      productName: json['ProductName'] as String?,
      productCode: json['ProductCode'] as String?,
      manufactureDate: json['ManufactureDate'] as String?,
      lastOTAdate: json['LastOTAdate'] as String?,
      firmwareVersion: json['Firmwareversion'] as String?,
      macId: json['MacId'] as String?,
      ipAddress: json['IPAddress'] as String?,
      serialNo: json['SerialNo'] as String?,
      isLive: json['IsLive'] as bool?,
      isActive: json['IsActive'] as bool?,
      inDashboard: json['InDashboard'] as bool?,
      sensors: (json['Sensors'] as List<dynamic>?)
          ?.map((e) => SensorData.fromJson(e as Map<String, dynamic>))
          .toList() ??
          <SensorData>[],
      createdBy: json['CreatedBy'] as String?,
      createdDate: json['CreatedDate'] as String?,
      img: json['Img'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'DeviceId': deviceId,
      'DeviceName': deviceName,
      'SiteName': siteName,
      'RoomName': roomName,
      'EdgeId': edgeId,
      'UserId': userId,
      'SiteId': siteId,
      'RoomId': roomId,
      'ProductName': productName,
      'ProductCode': productCode,
      'ManufactureDate': manufactureDate,
      'LastOTAdate': lastOTAdate,
      'Firmwareversion': firmwareVersion,
      'MacId': macId,
      'IPAddress': ipAddress,
      'SerialNo': serialNo,
      'IsLive': isLive,
      'IsActive': isActive,
      'InDashboard': inDashboard,
      'Sensors': sensors,
      'CreatedBy': createdBy,
      'CreatedDate': createdDate,
      'Img': img,
    };
  }
}

class SensorData {
  final int sensorId;
  final int componentId;
  final String componentName;
  final int sequenceNo;
  final String liveData;
  final String unit;
  final String date;
  final String time;
  final bool sensorFlag;
  final String imgs;

  SensorData({
    required this.sensorId,
    required this.componentId,
    required this.componentName,
    required this.sequenceNo,
    required this.liveData,
    required this.unit,
    required this.date,
    required this.time,
    required this.sensorFlag,
    required this.imgs,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      sensorId: json['SensorId'] ?? 0,
      componentId: json['ComponentId'] ?? 0,
      componentName: json['ComponentName'] ?? '',
      sequenceNo: json['SequenceNo'] ?? 0,
      liveData: json['LiveData'] ?? '',
      unit: json['Unit'] ?? '',
      date: json['Date'] ?? '',
      time: json['Time'] ?? '',
      sensorFlag: json['SensorFlag'] ?? false,
      imgs: json['Imgs'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'SensorId': sensorId,
      'ComponentId': componentId,
      'ComponentName': componentName,
      'SequenceNo': sequenceNo,
      'LiveData': liveData,
      'Unit': unit,
      'Date': date,
      'Time': time,
      'SensorFlag': sensorFlag,
      'Imgs': imgs,
    };
  }
}