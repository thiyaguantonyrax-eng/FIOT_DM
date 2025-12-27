class VendorDeviceResponse {
  final String jsonId;
  final String userId;
  final List<VendorDevice> data;

  const VendorDeviceResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory VendorDeviceResponse.fromJson(Map<String, dynamic> json) {
    return VendorDeviceResponse(
      jsonId: json['JsonId']?.toString() ?? '',
      userId: json['UserId']?.toString() ?? '',
      data: (json['Data'] as List<dynamic>? ?? [])
          .map((e) => VendorDevice.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'JsonId': jsonId,
    'UserId': userId,
    'Data': data.map((e) => e.toJson()).toList(),
  };
}

class VendorDevice {
  final int vendorDeviceId;
  final String vendorDeviceName;
  final String edgeId;
  final int vendorId;
  final String productName;
  final String productCode;
  final bool isActive;
  final List<Sensor> sensors;
  final String createdBy;
  final String createdDate;
  final String img;

  const VendorDevice({
    required this.vendorDeviceId,
    required this.vendorDeviceName,
    required this.edgeId,
    required this.vendorId,
    required this.productName,
    required this.productCode,
    required this.isActive,
    required this.sensors,
    required this.createdBy,
    required this.createdDate,
    required this.img,
  });

  factory VendorDevice.fromJson(Map<String, dynamic> json) {
    return VendorDevice(
      vendorDeviceId: json['VendorDeviceId'] ?? 0,
      vendorDeviceName: json['VendorDeviceName'] ?? '',
      edgeId: json['EdgeId']?.toString() ?? '',
      vendorId: json['VendorId'] ?? 0,
      productName: json['ProductName'] ?? '',
      productCode: json['ProductCode'] ?? '',
      isActive: json['IsActive'] ?? false,
      sensors: (json['Sensors'] as List<dynamic>? ?? [])
          .map((e) => Sensor.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdBy: json['CreatedBy']?.toString() ?? '',
      createdDate: json['CreatedDate'] ?? '',
      img: json['Img'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'VendorDeviceId': vendorDeviceId,
    'VendorDeviceName': vendorDeviceName,
    'EdgeId': edgeId,
    'VendorId': vendorId,
    'ProductName': productName,
    'ProductCode': productCode,
    'IsActive': isActive,
    'Sensors': sensors.map((e) => e.toJson()).toList(),
    'CreatedBy': createdBy,
    'CreatedDate': createdDate,
    'Img': img,
  };
}

class Sensor {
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

  const Sensor({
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

  factory Sensor.fromJson(Map<String, dynamic> json) {
    return Sensor(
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

  Map<String, dynamic> toJson() => {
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
