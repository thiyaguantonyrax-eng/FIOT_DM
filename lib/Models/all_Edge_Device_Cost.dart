class DeviceResponseTotalCost {
  final String jsonId;
  final String userId;
  final List<AdminDeviceCostData> data;

  DeviceResponseTotalCost({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory DeviceResponseTotalCost.fromJson(Map<String, dynamic> json) {
    return DeviceResponseTotalCost(
      jsonId: json["JsonId"] ?? "",
      userId: json["UserId"] ?? "",
      data: (json["Data"] as List<dynamic>)
          .map((e) => AdminDeviceCostData.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    "JsonId": jsonId,
    "UserId": userId,
    "Data": data.map((e) => e.toJson()).toList(),
  };
}

class AdminDeviceCostData {
  final int edgeId;
  final String productName;
  final String productCode;
  final String configType;
  final List<String> category;
  final List<AdminCostComponent> components;
  final dynamic group;
  final double? Weight;
  final String? Description;
  final dynamic environments;
  final String? img;
  final bool isActive;
  final CostDetails? costDetails;

  AdminDeviceCostData({
    required this.edgeId,
    required this.productName,
    required this.productCode,
    required this.configType,
    required this.category,
    required this.components,
    this.group,
    this.Weight,
    this.Description,
    this.environments,
    this.img,
    required this.isActive,
    this.costDetails,
  });

  factory AdminDeviceCostData.fromJson(Map<String, dynamic> json) {
    return AdminDeviceCostData(
      edgeId: json["edgeId"] ?? 0,
      productName: json["productName"] ?? "",
      productCode: json["productCode"] ?? "",
      configType: json["configType"] ?? "",
      category: json["category"] != null
          ? List<String>.from(json["category"])
          : [],
      components: (json["components"] as List<dynamic>)
          .map((e) => AdminCostComponent.fromJson(e))
          .toList(),
      group: json["group"],
      Weight: json["weight"],
      Description: json["description"],
      environments: json["environments"],
      img: json["img"],
      isActive: json["isActive"] ?? false,
      costDetails: json["costDetails"] != null
          ? CostDetails.fromJson(json["costDetails"])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    "edgeId": edgeId,
    "productName": productName,
    "productCode": productCode,
    "configType": configType,
    "category": category,
    "components": components.map((e) => e.toJson()).toList(),
    "group": group,
    "weight":Weight,
    "description": Description,
    "environments": environments,
    "img": img,
    "isActive": isActive,
    "costDetails": costDetails?.toJson(),
  };
}

// ----------------------------------------------------------------------

class AdminCostComponent {
  final int componentId;
  final String componentName;
  final String sensorUnit;
  final List<dynamic> convertUnit;
  final List<ImageModel> imageUrl;

  AdminCostComponent({
    required this.componentId,
    required this.componentName,
    required this.sensorUnit,
    required this.convertUnit,
    required this.imageUrl,
  });

  factory AdminCostComponent.fromJson(Map<String, dynamic> json) {
    return AdminCostComponent(
      componentId: json["ComponentId"] ?? 0,
      componentName: json["ComponentName"] ?? "",
      sensorUnit: json["SensorUnit"] ?? "",
      convertUnit: json["ConvertUnit"] ?? [],
      imageUrl: (json["ImageUrl"] as List<dynamic>)
          .map((e) => ImageModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    "ComponentId": componentId,
    "ComponentName": componentName,
    "SensorUnit": sensorUnit,
    "ConvertUnit": convertUnit,
    "ImageUrl": imageUrl.map((e) => e.toJson()).toList(),
  };
}

class ImageModel {
  final String imgUrl;

  ImageModel({required this.imgUrl});

  factory ImageModel.fromJson(Map<String, dynamic> json) {
    return ImageModel(
      imgUrl: json["ImgUrl"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
    "ImgUrl": imgUrl,
  };
}

class CostDetails {
  final int deviceCostId;
  final int edgeId;
  final double price;
  final double tax;
  final double platformFee;
  final double discount;
  final List<Sharing> sharing;
  final ShippingInterval? shippingInterval;
  final Warrenty? warrenty;
  final dynamic subscription;
  final bool isActive;

  CostDetails({
    required this.deviceCostId,
    required this.edgeId,
    required this.price,
    required this.tax,
    required this.platformFee,
    required this.discount,
    required this.sharing,
    this.shippingInterval,
    this.warrenty,
    this.subscription,
    required this.isActive,
  });

  factory CostDetails.fromJson(Map<String, dynamic> json) {
    return CostDetails(
      deviceCostId: json["DeviceCostId"] ?? 0,
      edgeId: json["EdgeId"] ?? 0,
      price: (json["Price"] ?? 0).toDouble(),
      tax: (json["Tax"] ?? 0).toDouble(),
      platformFee: (json["PlatformFee"] ?? 0).toDouble(),
      discount: (json["Discount"] ?? 0).toDouble(),
      sharing: (json["Sharing"] as List<dynamic>)
          .map((e) => Sharing.fromJson(e))
          .toList(),
      shippingInterval: json["ShippingInterval"] != null
          ? ShippingInterval.fromJson(json["ShippingInterval"])
          : null,
      warrenty: json["Warrenty"] != null
          ? Warrenty.fromJson(json["Warrenty"])
          : null,
      subscription: json["Subscription"],
      isActive: json["IsActive"] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    "DeviceCostId": deviceCostId,
    "EdgeId": edgeId,
    "Price": price,
    "Tax": tax,
    "PlatformFee": platformFee,
    "Discount": discount,
    "Sharing": sharing.map((e) => e.toJson()).toList(),
    "ShippingInterval": shippingInterval?.toJson(),
    "Warrenty": warrenty?.toJson(),
    "Subscription": subscription,
    "IsActive": isActive,
  };
}

class Sharing {
  final String name;
  final String percentage;

  Sharing({
    required this.name,
    required this.percentage,
  });

  factory Sharing.fromJson(Map<String, dynamic> json) {
    return Sharing(
      name: json["name"] ?? "",
      percentage: json["percentage"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
    "name": name,
    "percentage": percentage,
  };
}

class ShippingInterval {
  final String day;

  ShippingInterval({required this.day});

  factory ShippingInterval.fromJson(Map<String, dynamic> json) =>
      ShippingInterval(day: json["day"] ?? "");

  Map<String, dynamic> toJson() => {"day": day};
}

class Warrenty {
  final String month;

  Warrenty({required this.month});

  factory Warrenty.fromJson(Map<String, dynamic> json) =>
      Warrenty(month: json["month"] ?? "");

  Map<String, dynamic> toJson() => {"month": month};
}
