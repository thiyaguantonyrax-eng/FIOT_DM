import 'dart:convert';

class CartItem {
  final int edgeid;
  final String productCode;
  final String productName;
  final String image;
  final int qty;
  final double price;        // unit price
  final double tax;          // unit tax
  final double platformFee;  // unit fee
  final double unitTotal;    // unit price + tax + fee

  CartItem({
    required this.edgeid,
    required this.productCode,
    required this.productName,
    required this.image,
    required this.qty,
    required this.price,
    required this.tax,
    required this.platformFee,
    required this.unitTotal,
  });

  CartItem copyWith({
    int? edgeid,
    String? productCode,
    String? productName,
    String? image,
    int? qty,
    double? price,
    double? tax,
    double? platformFee,
    double? unitTotal,
  }) {
    return CartItem(
      edgeid: edgeid ?? this.edgeid,
      productCode: productCode ?? this.productCode,
      productName: productName ?? this.productName,
      image: image ?? this.image,
      qty: qty ?? this.qty,
      price: price ?? this.price,
      tax: tax ?? this.tax,
      platformFee: platformFee ?? this.platformFee,
      unitTotal: unitTotal ?? this.unitTotal,
    );
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      edgeid: (map['edgeid'] ?? 0),
      productCode: (map['productCode'] ?? '').toString(),
      productName: (map['productName'] ?? '').toString(),
      image: (map['image'] ?? '').toString(),
      qty: (map['qty'] ?? 1) as int,
      price: (map['price'] ?? 0).toDouble(),
      tax: (map['tax'] ?? 0).toDouble(),
      platformFee: (map['platformFee'] ?? 0).toDouble(),
      unitTotal: (map['unitTotal'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
    'edgeid':edgeid,
    'productCode': productCode,
    'productName': productName,
    'image': image,
    'qty': qty,
    'price': price,
    'tax': tax,
    'platformFee': platformFee,
    'unitTotal': unitTotal,
  };

  static List<CartItem> listFromJsonString(String raw) {
    final list = (jsonDecode(raw) as List).cast<dynamic>();
    return list
        .map((e) => CartItem.fromMap((e as Map).cast<String, dynamic>()))
        .toList();
  }

  static String listToJsonString(List<CartItem> items) {
    final list = items.map((e) => e.toMap()).toList();
    return jsonEncode(list);
  }
}
