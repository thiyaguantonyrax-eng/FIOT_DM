import 'dart:convert';

class ProductCatalogResponse {
  final String? jsonId;
  final String? userId;
  final List<ProductItem> data;

  ProductCatalogResponse({
    this.jsonId,
    this.userId,
    required this.data,
  });

  factory ProductCatalogResponse.fromJson(Map<String, dynamic> json) {
    return ProductCatalogResponse(
      jsonId: json['JsonId'] as String?,
      userId: json['UserId'] as String?,
      data: (json['Data'] as List<dynamic>? ?? [])
          .map((e) => ProductItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'JsonId': jsonId,
    'UserId': userId,
    'Data': data.map((e) => e.toJson()).toList(),
  };

  static ProductCatalogResponse fromJsonString(String source) =>
      ProductCatalogResponse.fromJson(json.decode(source) as Map<String, dynamic>);
  String toJsonString() => json.encode(toJson());
}

/// -------------------- Product / Device --------------------

class ProductItem {
  final int? edgeId;
  final String? productName;
  final String? productCode;
  final String? configType;
  final List<String> category;
  final List<ProductComponent> components;
  final dynamic group;         // Unknown/nullable in payload
  final dynamic environments;  // Unknown/nullable in payload
  final String? img;
  final bool? isActive;
  final DeviceCost1? costDetails;

  ProductItem({
    this.edgeId,
    this.productName,
    this.productCode,
    this.configType,
    this.category = const [],
    this.components = const [],
    this.group,
    this.environments,
    this.img,
    this.isActive,
    this.costDetails,
  });

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    return ProductItem(
      edgeId: json['edgeId'] as int?,
      productName: json['productName'] as String?,
      productCode: json['productCode'] as String?,
      configType: json['configType'] as String?,
      category: (json['category'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      components: (json['components'] as List<dynamic>? ?? [])
          .map((e) => ProductComponent.fromJson(e as Map<String, dynamic>))
          .toList(),
      group: json['group'],
      environments: json['environments'],
      img: json['img'] as String?,
      isActive: json['isActive'] as bool?,
      costDetails: json['costDetails'] == null
          ? null
          : DeviceCost1.fromJson(json['costDetails'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
    'edgeId': edgeId,
    'productName': productName,
    'productCode': productCode,
    'configType': configType,
    'category': category,
    'components': components.map((e) => e.toJson()).toList(),
    'group': group,
    'environments': environments,
    'img': img,
    'isActive': isActive,
    'costDetails': costDetails?.toJson(),
  };
}

/// -------------------- Component --------------------

class ProductComponent {
  final int? componentId;
  final String? componentName;
  final String? sensorUnit;
  final List<String> convertUnit;
  final List<ImageUrlItem> imageUrl;

  ProductComponent({
    this.componentId,
    this.componentName,
    this.sensorUnit,
    this.convertUnit = const [],
    this.imageUrl = const [],
  });

  factory ProductComponent.fromJson(Map<String, dynamic> json) {
    return ProductComponent(
      componentId: json['ComponentId'] as int?,
      componentName: json['ComponentName'] as String?,
      sensorUnit: json['SensorUnit'] as String?,
      convertUnit: (json['ConvertUnit'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      imageUrl: (json['ImageUrl'] as List<dynamic>? ?? [])
          .map((e) => ImageUrlItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'ComponentId': componentId,
    'ComponentName': componentName,
    'SensorUnit': sensorUnit,
    'ConvertUnit': convertUnit,
    'ImageUrl': imageUrl.map((e) => e.toJson()).toList(),
  };
}

class ImageUrlItem {
  final String? imgUrl;

  ImageUrlItem({this.imgUrl});

  factory ImageUrlItem.fromJson(Map<String, dynamic> json) =>
      ImageUrlItem(imgUrl: json['ImgUrl'] as String?);

  Map<String, dynamic> toJson() => {'ImgUrl': imgUrl};
}

/// -------------------- Cost Details (tolerant casing) --------------------
/// Matches the shapes you've been using earlier, but resilient to:
/// - Sharing keys: "name"/"Name", "percentage"/"Percentage"
/// - ShippingInterval: "day"/"Day"
/// - Warrenty: "month"/"Month"
class DeviceCost1 {
  final int? deviceCostId;
  final int? edgeId;
  final double? price;
  final double? tax;
  final double? platformFee;
  final List<Sharing> sharing;
  final ShippingInterval? shippingInterval;
  final Warranty? warranty;
  final bool? isActive;

  DeviceCost1({
    this.deviceCostId,
    this.edgeId,
    this.price,
    this.tax,
    this.platformFee,
    this.sharing = const [],
    this.shippingInterval,
    this.warranty,
    this.isActive,
  });

  factory DeviceCost1.fromJson(Map<String, dynamic> json) {
    num? _n(dynamic v) => v is num ? v : (v is String ? num.tryParse(v) : null);

    return DeviceCost1(
      deviceCostId: json['DeviceCostId'] as int?,
      edgeId: json['EdgeId'] as int?,
      price: _n(json['Price'])?.toDouble(),
      tax: _n(json['Tax'])?.toDouble(),
      platformFee: _n(json['PlatformFee'])?.toDouble(),
      sharing: (json['Sharing'] as List<dynamic>? ?? [])
          .map((e) => Sharing.fromJson(e as Map<String, dynamic>))
          .toList(),
      shippingInterval: json['ShippingInterval'] == null
          ? null
          : ShippingInterval.fromJson(
          json['ShippingInterval'] as Map<String, dynamic>),
      warranty: json['Warrenty'] == null
          ? null
          : Warranty.fromJson(json['Warrenty'] as Map<String, dynamic>),
      isActive: json['IsActive'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
    'DeviceCostId': deviceCostId,
    'EdgeId': edgeId,
    'Price': price,
    'Tax': tax,
    'PlatformFee': platformFee,
    'Sharing': sharing.map((e) => e.toJson()).toList(),
    'ShippingInterval': shippingInterval?.toJson(),
    'Warrenty': warranty?.toJson(),
    'IsActive': isActive,
  };
}

class Sharing {
  final String? name;
  final String? percentage;

  Sharing({this.name, this.percentage});

  factory Sharing.fromJson(Map<String, dynamic> json) => Sharing(
    name: (json['name'] ?? json['Name']) as String?,
    percentage: (json['percentage'] ?? json['Percentage']) as String?,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'percentage': percentage,
  };
}

class ShippingInterval {
  final String? day;

  ShippingInterval({this.day});

  factory ShippingInterval.fromJson(Map<String, dynamic> json) =>
      ShippingInterval(day: (json['day'] ?? json['Day']) as String?);

  Map<String, dynamic> toJson() => {'day': day};
}

class Warranty {
  final String? month;

  Warranty({this.month});

  factory Warranty.fromJson(Map<String, dynamic> json) =>
      Warranty(month: (json['month'] ?? json['Month']) as String?);

  Map<String, dynamic> toJson() => {'month': month};
}
