class EkartResponse {
  final String jsonId;
  final String userId;
  final List<EkartOrder1> data;

  EkartResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory EkartResponse.fromJson(Map<String, dynamic> json) {
    return EkartResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List?)
          ?.map((e) => EkartOrder1.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'JsonId': jsonId,
      'UserId': userId,
      'Data': data.map((e) => e.toJson()).toList(),
    };
  }
}

class EkartOrder1 {
  final int ekartId;
  final int userId;
  final String orderId;
  final double price;
  final double shipping;
  final double totalPrice;
  final double discount;
  final String paymentStatus;
  final String orderStatus;
  final DateTime orderPlacedOn;
  final String address;
  final List<DeviceItem1> deviceList;
  final bool isActive;

  EkartOrder1({
    required this.ekartId,
    required this.userId,
    required this.orderId,
    required this.price,
    required this.shipping,
    required this.totalPrice,
    required this.discount,
    required this.paymentStatus,
    required this.orderStatus,
    required this.orderPlacedOn,
    required this.address,
    required this.deviceList,
    required this.isActive,
  });

  factory EkartOrder1.fromJson(Map<String, dynamic> json) {
    return EkartOrder1(
      ekartId: json['EkartId'] ?? 0,
      userId: json['UserId'] ?? 0,
      orderId: json['OrderId'] ?? '',
      price: (json['Price'] ?? 0).toDouble(),
      shipping: (json['Shipping'] ?? 0).toDouble(),
      totalPrice: (json['TotalPrice'] ?? 0).toDouble(),
      discount: (json['Discount'] ?? 0).toDouble(),
      paymentStatus: json['PaymentStatus'] ?? '',
      orderStatus: json['OrderStatus'] ?? '',
      orderPlacedOn: DateTime.tryParse(json['OrderPlacedOn'] ?? '') ?? DateTime.now(),
      address: json['Address'] ?? '',
      deviceList: (json['DeviceList'] as List?)
          ?.map((e) => DeviceItem1.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      isActive: json['IsActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'EkartId': ekartId,
      'UserId': userId,
      'OrderId': orderId,
      'Price': price,
      'Shipping': shipping,
      'TotalPrice': totalPrice,
      'Discount': discount,
      'PaymentStatus': paymentStatus,
      'OrderStatus': orderStatus,
      'OrderPlacedOn': orderPlacedOn.toIso8601String(),
      'Address': address,
      'DeviceList': deviceList.map((e) => e.toJson()).toList(),
      'IsActive': isActive,
    };
  }
}

class DeviceItem1 {
  final int edgeId;
  final String productName;
  final double price;
  final int quantity;
  final String manufacturer;

  DeviceItem1({
    required this.edgeId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.manufacturer,
  });

  factory DeviceItem1.fromJson(Map<String, dynamic> json) {
    return DeviceItem1(
      edgeId: json['EdgeId'] ?? 0,
      productName: json['ProductName'] ?? '',
      price: (json['Price'] ?? 0).toDouble(),
      quantity: json['Quantity'] ?? 0,
      manufacturer: json['Manufacturer'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'EdgeId': edgeId,
      'ProductName': productName,
      'Price': price,
      'Quantity': quantity,
      'Manufacturer': manufacturer,
    };
  }
}
