class EkartOrder {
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
  final List<DeviceItem> deviceList;
  final bool isActive;

  EkartOrder({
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

  factory EkartOrder.fromJson(Map<String, dynamic> json) {
    return EkartOrder(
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
          ?.map((e) => DeviceItem.fromJson(e as Map<String, dynamic>))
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

class DeviceItem {
  final int edgeId;
  final String productName;
  final double price;
  final int quantity;
  final String manufacturer;

  DeviceItem({
    required this.edgeId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.manufacturer,
  });

  factory DeviceItem.fromJson(Map<String, dynamic> json) {
    return DeviceItem(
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
