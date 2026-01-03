class UserDashboardData {
  final String jsonId;
  final String userId;
  final SiteData data;

  UserDashboardData({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory UserDashboardData.fromJson(Map<String, dynamic> json) {
    return UserDashboardData(
      jsonId: (json['JsonId'] ?? '').toString(),
      userId: (json['UserId'] ?? '').toString(),
      data: SiteData.fromJson(json['Data'] as Map<String, dynamic>? ?? const {}),
    );
  }

  Map<String, dynamic> toJson() => {
    'JsonId': jsonId,
    'UserId': userId,
    'Data': data.toJson(),
  };
}

class SiteData {
  final int siteId;
  final String siteName;
  final String address;
  final List<Room> room;

  SiteData({
    required this.siteId,
    required this.siteName,
    required this.address,
    required this.room,
  });

  factory SiteData.fromJson(Map<String, dynamic> json) {
    final roomsJson = json['Room'] as List<dynamic>? ?? const [];
    return SiteData(
      siteId: _asInt(json['SiteId']),
      siteName: (json['SiteName'] ?? '').toString(),
      address: (json['Address'] ?? '').toString(),
      room: roomsJson.map((e) => Room.fromJson(e as Map<String, dynamic>? ?? const {})).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'SiteId': siteId,
    'SiteName': siteName,
    'Address': address,
    'Room': room.map((e) => e.toJson()).toList(),
  };
}

class Room {
  final int roomId;
  final String roomName;
  final List<DeviceDetail> deviceDetail;

  Room({
    required this.roomId,
    required this.roomName,
    required this.deviceDetail,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    final devicesJson = json['DeviceDetail'] as List<dynamic>? ?? const [];
    return Room(
      roomId: _asInt(json['RoomId']),
      roomName: (json['RoomName'] ?? 'Room').toString(),
      deviceDetail: devicesJson
          .map((e) => DeviceDetail.fromJson(e as Map<String, dynamic>? ?? const {}))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'RoomId': roomId,
    'RoomName': roomName,
    'DeviceDetail': deviceDetail.map((e) => e.toJson()).toList(),
  };
}

class DeviceDetail {
  final String productCode;
  final String productName;
  final String macId;
  final int deviceId;
  final String deviceName;
  final String ipAddress;
  final String edgeId; // keep as String, your UI parses it as string
  final String serialNo;
  final String manufactureDate;
  final String lastOTAdate;
  final String firmwareversion;
  final String lastCommunicationOn;
  final bool isLive;
  final List<Sensor> sensors;
  final String img;

  DeviceDetail({
    required this.productCode,
    required this.productName,
    required this.macId,
    required this.deviceId,
    required this.deviceName,
    required this.ipAddress,
    required this.edgeId,
    required this.serialNo,
    required this.manufactureDate,
    required this.lastOTAdate,
    required this.firmwareversion,
    required this.lastCommunicationOn,
    required this.isLive,
    required this.sensors,
    required this.img,
  });

  factory DeviceDetail.fromJson(Map<String, dynamic> json) {
    final sensorsJson = json['Sensors'] as List<dynamic>? ?? const [];
    return DeviceDetail(
      productCode: (json['ProductCode'] ?? '').toString(),
      productName: (json['ProductName'] ?? '').toString(),
      macId: (json['MacId'] ?? '').toString(),
      deviceId: _asInt(json['DeviceId']),
      deviceName: (json['DeviceName'] ?? '').toString(),
      ipAddress: (json['IPAddress'] ?? '').toString(),
      edgeId: (json['EdgeId'] ?? '').toString(),
      serialNo: (json['SerialNo'] ?? '').toString(),
      manufactureDate: (json['ManufactureDate'] ?? '').toString(),
      lastOTAdate: (json['LastOTAdate'] ?? '').toString(),
      firmwareversion: (json['Firmwareversion'] ?? '').toString(),
      lastCommunicationOn: (json['LastCommunicationOn'] ?? '').toString(),
      isLive: _asBool(json['IsLive']),
      sensors: sensorsJson.map((e) => Sensor.fromJson(e as Map<String, dynamic>? ?? const {})).toList(),
      img: (json['Img'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'ProductCode': productCode,
    'ProductName': productName,
    'MacId': macId,
    'DeviceId': deviceId,
    'DeviceName': deviceName,
    'IPAddress': ipAddress,
    'EdgeId': edgeId,
    'SerialNo': serialNo,
    'ManufactureDate': manufactureDate,
    'LastOTAdate': lastOTAdate,
    'Firmwareversion': firmwareversion,
    'LastCommunicationOn': lastCommunicationOn,
    'IsLive': isLive,
    'Sensors': sensors.map((e) => e.toJson()).toList(),
    'Img': img,
  };
}

class Sensor {
  final int sno;
  final int componentId;
  final String componentName;
  final String? value; // can be null in your JSON
  final String unit;
  final String img;
  final String alert;

  Sensor({
    required this.sno,
    required this.componentId,
    required this.componentName,
    required this.value,
    required this.unit,
    required this.img,
    required this.alert,
  });

  factory Sensor.fromJson(Map<String, dynamic> json) {
    return Sensor(
      sno: _asInt(json['Sno']),
      componentId: _asInt(json['ComponentId']),
      componentName: (json['ComponentName'] ?? '').toString(),
      value: json['Value'] == null ? null : json['Value'].toString(),
      unit: (json['Unit'] ?? '').toString(),
      img: (json['Img'] ?? '').toString(),
      alert: (json['Alert'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'Sno': sno,
    'ComponentId': componentId,
    'ComponentName': componentName,
    'Value': value,
    'Unit': unit,
    'Img': img,
    'Alert': alert,
  };
}

int _asInt(dynamic v) {
  if (v is int) return v;
  if (v is String) return int.tryParse(v) ?? 0;
  if (v is num) return v.toInt();
  return 0;
}

bool _asBool(dynamic v) {
  if (v is bool) return v;
  if (v is String) {
    final s = v.toLowerCase().trim();
    if (s == 'true' || s == '1' || s == 'yes') return true;
    if (s == 'false' || s == '0' || s == 'no') return false;
  }
  if (v is num) return v != 0;
  return false;
}
