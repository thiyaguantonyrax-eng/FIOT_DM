class DevicesPayload {
  final String jsonId;
  final String userId;
  final List<EdgeDeviceModel> data1;

  DevicesPayload({
    required this.jsonId,
    required this.userId,
    required this.data1,
  });

  factory DevicesPayload.fromJson(Map<String, dynamic> json) {
    return DevicesPayload(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data1: (json['Data'] as List<dynamic>? ?? [])
          .map((e) => EdgeDeviceModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'JsonId': jsonId,
    'UserId': userId,
    'Data': data1.map((e) => e.toJson()).toList(),
  };
}


class EdgeDeviceModel {
  final int edgeId;
  final String productName;
  final String productCode;
  final String configType;
  final List<String> category;
  final bool isActive;
  final bool Secure;
  final List<Component1> components;
  final String? group;
  final double? Weight;
  final String? Description;
  final bool IsBest;
  final bool IsTrending;
  final String Broucher;
  final List<dynamic> environments;
  final String img;

  EdgeDeviceModel({
    required this.edgeId,
    required this.productName,
    required this.productCode,
    required this.configType,
    required this.category,
    required this.isActive,
    required this.Secure,
    required this.components,
    required this.group,
    required this.Weight,
    required this.Description,
    required this.environments,
    required this.img,
    required this.IsBest,
    required this.IsTrending,
    required this.Broucher,
  });

  factory EdgeDeviceModel.fromJson(Map<String, dynamic> json) {
    return EdgeDeviceModel(
      edgeId: json['EdgeId'] ?? 0,
      productName: json['ProductName'] ?? '',
      productCode: json['ProductCode'] ?? '',
      configType: json['ConfigType'] ?? '',
      category: List<String>.from(json['Category'] ?? []),
      isActive: json['IsActive'] ?? false,
      Secure: json['IsSecure'] ?? false,
      components: (json['Components'] as List<dynamic>?)
          ?.map((e) => Component1.fromJson(e))
          .toList() ??
          [],
      group: json['Group'],
      Weight: json['Weight'] ?? 0.0,
      Description: json['Description'],
      environments: json['Environments'] ?? [],
      img: json['Img'] ?? '',
      IsBest: json['IsBest'] ?? false,
      IsTrending: json['IsTrending'] ?? false,
      Broucher: json['Broucher'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'EdgeId': edgeId,
      'ProductName': productName,
      'ProductCode': productCode,
      'ConfigType': configType,
      'Category': category,
      'IsActive': isActive,
      'IsSecure': Secure,
      'Components': components.map((e) => e.toJson()).toList(),
      'Group': group,
      'Weight': Weight,
      'Description': Description,
      'Environments': environments,
      'Img': img,
      'IsBest': IsBest,
      'IsTrending': IsTrending,
      'Broucher': Broucher,
    };
  }
}

class Component1 {
  final int componentId;
  final String componentName;
  final String sensorUnit;
  final List<dynamic> convertUnit;
  final List<ImageUrl1> imageUrl;

  Component1({
    required this.componentId,
    required this.componentName,
    required this.sensorUnit,
    required this.convertUnit,
    required this.imageUrl,
  });

  factory Component1.fromJson(Map<String, dynamic> json) {
    return Component1(
      componentId: json['ComponentId'] ?? 0,
      componentName: json['ComponentName'] ?? '',
      sensorUnit: json['SensorUnit'] ?? '',
      convertUnit: json['ConvertUnit'] ?? [],
      imageUrl: (json['ImageUrl'] as List<dynamic>?)
          ?.map((e) => ImageUrl1.fromJson(e))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ComponentId': componentId,
      'ComponentName': componentName,
      'SensorUnit': sensorUnit,
      'ConvertUnit': convertUnit,
      'ImageUrl': imageUrl.map((e) => e.toJson()).toList(),
    };
  }
}

class ImageUrl1 {
  final String imgUrl;

  ImageUrl1({required this.imgUrl});

  factory ImageUrl1.fromJson(Map<String, dynamic> json) {
    return ImageUrl1(
      imgUrl: json['ImgUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ImgUrl': imgUrl,
    };
  }
}
