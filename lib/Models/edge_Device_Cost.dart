import 'dart:convert';

class DeviceCost {
  int? deviceCostId;
  int? edgeId;
  double? price;
  double? tax;
  double? platformFee;
  double? discount;
  List<Sharing>? sharing;
  ShippingInterval? shippingInterval;
  Warranty? warranty;
  bool? isActive;

  DeviceCost({
    this.deviceCostId,
    this.edgeId,
    this.price,
    this.tax,
    this.platformFee,
    this.discount,
    this.sharing,
    this.shippingInterval,
    this.warranty,
    this.isActive,
  });

  factory DeviceCost.fromJson(Map<String, dynamic> json) => DeviceCost(
    deviceCostId: json['DeviceCostId'],
    edgeId: json['EdgeId'],
    price: (json['Price'] as num?)?.toDouble(),
    tax: (json['Tax'] as num?)?.toDouble(),
    platformFee: (json['PlatformFee'] as num?)?.toDouble(),
    discount: (json['Discount'] as num?)?.toDouble(),
    sharing: (json['Sharing'] as List<dynamic>?)
        ?.map((e) => Sharing.fromJson(e))
        .toList(),
    shippingInterval: json['ShippingInterval'] != null
        ? ShippingInterval.fromJson(json['ShippingInterval'])
        : null,
    warranty: json['Warrenty'] != null
        ? Warranty.fromJson(json['Warrenty'])
        : null,
    isActive: json['IsActive'],
  );

  Map<String, dynamic> toJson() => {
    'DeviceCostId': deviceCostId,
    'EdgeId': edgeId,
    'Price': price,
    'Tax': tax,
    'PlatformFee': platformFee,
    'Discount': discount,
    'Sharing': sharing?.map((e) => e.toJson()).toList(),
    'ShippingInterval': shippingInterval?.toJson(),
    'Warrenty': warranty?.toJson(),
    'IsActive': isActive,
  };

  static DeviceCost fromJsonString(String str) =>
      DeviceCost.fromJson(json.decode(str));

  String toJsonString() => json.encode(toJson());
}

class Sharing {
  String? name;
  String? percentage;

  Sharing({this.name, this.percentage});

  factory Sharing.fromJson(Map<String, dynamic> json) => Sharing(
    name: json['Name'],
    percentage: json['Percentage'],
  );

  Map<String, dynamic> toJson() => {
    'Name': name,
    'Percentage': percentage,
  };
}

class ShippingInterval {
  String? day;

  ShippingInterval({this.day});

  factory ShippingInterval.fromJson(Map<String, dynamic> json) =>
      ShippingInterval(day: json['Day']);

  Map<String, dynamic> toJson() => {'Day': day};
}

class Warranty {
  String? month;

  Warranty({this.month});

  factory Warranty.fromJson(Map<String, dynamic> json) =>
      Warranty(month: json['Month']);

  Map<String, dynamic> toJson() => {'Month': month};
}
