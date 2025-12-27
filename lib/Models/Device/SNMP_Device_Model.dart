class SnmpDevicePostModel {
  final int snmpEdgeId;
  final int edgeId;
  final String deviceType;
  final String deviceName;
  final String manufacturer;
  final String modelNo;
  final String ipAddress;
  final bool isActive;
  final String img;
  final List<ComponentModel> components;

  SnmpDevicePostModel({
    required this.snmpEdgeId,
    required this.edgeId,
    required this.deviceType,
    required this.deviceName,
    required this.manufacturer,
    required this.modelNo,
    required this.ipAddress,
    required this.isActive,
    required this.img,
    required this.components,
  });

  factory SnmpDevicePostModel.fromJson(Map<String, dynamic> json) {
    return SnmpDevicePostModel(
      snmpEdgeId: json['SnmpEdgeId'] ?? 0,
      edgeId: json['EdgeId'] ?? 0,
      deviceType: json['DeviceType'] ?? '',
      deviceName: json['DeviceName'] ?? '',
      manufacturer: json['Manufacturer'] ?? '',
      modelNo: json['ModelNo'] ?? '',
      ipAddress: json['IPAddress'] ?? '',
      isActive: json['IsActive'] ?? false,
      img: json['Img'] ?? '',
      components: (json['Components'] as List<dynamic>? ?? [])
          .map((e) => ComponentModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "SnmpEdgeId": snmpEdgeId,
      "EdgeId": edgeId,
      "DeviceType": deviceType,
      "DeviceName": deviceName,
      "Manufacturer": manufacturer,
      "ModelNo": modelNo,
      "IPAddress": ipAddress,
      "IsActive": isActive,
      "Img": img,
      "Components": components.map((e) => e.toJson()).toList(),
    };
  }
}

class ComponentModel {
  final int componentId;
  final String componentName;
  final String sensorUnit;
  final List<String> convertUnit;
  final List<ImageModel> imageUrl;

  ComponentModel({
    required this.componentId,
    required this.componentName,
    required this.sensorUnit,
    required this.convertUnit,
    required this.imageUrl,
  });

  factory ComponentModel.fromJson(Map<String, dynamic> json) {
    return ComponentModel(
      componentId: json['ComponentId'] ?? 0,
      componentName: json['ComponentName'] ?? '',
      sensorUnit: json['SensorUnit'] ?? '',
      convertUnit: (json['ConvertUnit'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      imageUrl: (json['ImageUrl'] as List<dynamic>? ?? [])
          .map((e) => ImageModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "ComponentId": componentId,
      "ComponentName": componentName,
      "SensorUnit": sensorUnit,
      "ConvertUnit": convertUnit,
      "ImageUrl": imageUrl.map((e) => e.toJson()).toList(),
    };
  }
}

class ImageModel {
  final String imgUrl;

  ImageModel({required this.imgUrl});

  factory ImageModel.fromJson(Map<String, dynamic> json) {
    return ImageModel(
      imgUrl: json['ImgUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "ImgUrl": imgUrl,
    };
  }
}
