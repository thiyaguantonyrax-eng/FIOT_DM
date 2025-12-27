class StockShippingListResponse {
  final String jsonId;
  final String? userId;
  final List<StockShippingList> data;

  StockShippingListResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory StockShippingListResponse.fromJson(Map<String, dynamic> json) {
    return StockShippingListResponse(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'],
      data: (json['Data'] as List? ?? [])
          .map((e) => StockShippingList.fromJson(e))
          .toList(),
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


class StockShippingList {
  final int ekartId;
  final int userId;
  final String orderId;
  final double price;
  final double shipping;
  final double totalTax;
  final double platformFee;
  final double totalPrice;
  final double discount;
  final String paymentStatus;
  final String orderStatus;
  final DateTime orderPlacedOn;
  final String address;
  final String? pincode;
  final String? country;
  final List<StockShipping> deviceList;
  final bool isActive;

  StockShippingList({
    required this.ekartId,
    required this.userId,
    required this.orderId,
    required this.price,
    required this.shipping,
    required this.totalTax,
    required this.platformFee,
    required this.totalPrice,
    required this.discount,
    required this.paymentStatus,
    required this.orderStatus,
    required this.orderPlacedOn,
    required this.address,
    required this.pincode,
    required this.country,
    required this.deviceList,
    required this.isActive,
  });

  factory StockShippingList.fromJson(Map<String, dynamic> json) {
    return StockShippingList(
      ekartId: json['EkartId'] ?? 0,
      userId: json['UserId'] ?? 0,
      orderId: json['OrderId'] ?? '',
      price: (json['Price'] ?? 0).toDouble(),
      shipping: (json['Shipping'] ?? 0).toDouble(),
      totalTax: (json['TotalTax'] ?? 0).toDouble(),
      platformFee: (json['PlatformFee'] ?? 0).toDouble(),
      totalPrice: (json['TotalPrice'] ?? 0).toDouble(),
      discount: (json['Discount'] ?? 0).toDouble(),
      paymentStatus: json['PaymentStatus'] ?? '',
      orderStatus: json['OrderStatus'] ?? '',
      orderPlacedOn: DateTime.parse(
        (json['OrderPlacedOn'] ?? '').replaceAll(' ', 'T'),
      ),
      address: json['Address'] ?? '',
      pincode: json['Pincode'],
      country: json['Country'],
      deviceList: (json['DeviceList'] as List? ?? [])
          .map((e) => StockShipping.fromJson(e))
          .toList(),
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
      'TotalTax': totalTax,
      'PlatformFee': platformFee,
      'TotalPrice': totalPrice,
      'Discount': discount,
      'PaymentStatus': paymentStatus,
      'OrderStatus': orderStatus,
      'OrderPlacedOn': orderPlacedOn.toIso8601String(),
      'Address': address,
      'Pincode': pincode,
      'Country': country,
      'DeviceList': deviceList.map((e) => e.toJson()).toList(),
      'IsActive': isActive,
    };
  }
}

class StockShipping {
  final int edgeId;
  final String productName;
  final double price;
  final int quantity;
  final String manufacturer;
  final String? productImg;

  StockShipping({
    required this.edgeId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.manufacturer,
    required this.productImg,
  });

  factory StockShipping.fromJson(Map<String, dynamic> json) {
    return StockShipping(
      edgeId: json['EdgeId'] ?? 0,
      productName: json['ProductName'] ?? '',
      price: (json['Price'] ?? 0).toDouble(),
      quantity: json['Quantity'] ?? 0,
      manufacturer: json['Manufacturer'] ?? '',
      productImg: json['ProductImg'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'EdgeId': edgeId,
      'ProductName': productName,
      'Price': price,
      'Quantity': quantity,
      'Manufacturer': manufacturer,
      'ProductImg': productImg,
    };
  }
}
