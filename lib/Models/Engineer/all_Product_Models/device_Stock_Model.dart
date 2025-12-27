import 'dart:convert';

class GetAllProductModelResponse {
  final String jsonId;
  final String userId;
  final List<StockInsertModel> data;

  GetAllProductModelResponse({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory GetAllProductModelResponse.fromJson(Map<String, dynamic> json) {
    return GetAllProductModelResponse(
      jsonId: json["JsonId"] ?? "",
      userId: json["UserId"] ?? "",
      data: (json["Data"] as List<dynamic>)
          .map((e) => StockInsertModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    "JsonId": jsonId,
    "UserId": userId,
    "Data": data.map((e) => e.toJson()).toList(),
  };
}

class StockInsertModel {
  final int? productId;
  final int? edgeId;
  final String? productGroupName;
  final String? productName;
  final String? partNo;
  final int? quantity;
  final String? manufacturer;
  final int? minStockQuantity;
  final String? productCode;
  final int? issuedQty;
  final int? shippedQty;
  final int? returnQty;
  final int? packingQty;
  final double? weight;
  final String? model;
  final double? price;
  final double? platformFee;
  final String? warranty;
  final String? createdBy;
  final String? createdDate;
  final String? updatedBy;
  final String? updatedDate;
  final bool? isActive;
  final List<String>? keywords;

  StockInsertModel({
    this.productId,
    this.edgeId,
    this.productGroupName,
    this.productName,
    this.partNo,
    this.quantity,
    this.manufacturer,
    this.minStockQuantity,
    this.productCode,
    this.issuedQty,
    this.shippedQty,
    this.returnQty,
    this.packingQty,
    this.weight,
    this.model,
    this.price,
    this.platformFee,
    this.warranty,
    this.createdBy,
    this.createdDate,
    this.updatedBy,
    this.updatedDate,
    this.isActive,
    this.keywords,
  });

  factory StockInsertModel.fromJson(Map<String, dynamic> json) {
    return StockInsertModel(
      productId: json['ProductId'],
      edgeId: json['EdgeId'],
      productGroupName: json['ProductGroupName'],
      productName: json['ProductName'],
      partNo: json['PartNo'],
      quantity: json['Quantity'],
      manufacturer: json['Manufacturer'],
      minStockQuantity: json['MinStockQuantity'],
      productCode: json['ProductCode'],
      issuedQty: json['IssuedQty'],
      shippedQty: json['ShippedQty'],
      returnQty: json['ReturnQty'],
      packingQty: json['PackingQty'],
      weight: (json['Weight'] as num?)?.toDouble(),
      model: json['Model'],
      price: (json['Price'] as num?)?.toDouble(),
      platformFee: (json['PlatformFee'] as num?)?.toDouble(),
      warranty: json['Warranty'],
      createdBy: json['CreatedBy'],
      createdDate: json['CreatedDate'],
      updatedBy: json['UpdatedBy'],
      updatedDate: json['UpdatedDate'],
      isActive: json['IsActive'],
      keywords: json['Keywords'] != null
          ? List<String>.from(json['Keywords'])
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ProductId': productId,
      'EdgeId': edgeId,
      'ProductGroupName': productGroupName,
      'ProductName': productName,
      'PartNo': partNo,
      'Quantity': quantity,
      'Manufacturer': manufacturer,
      'MinStockQuantity': minStockQuantity,
      'ProductCode': productCode,
      'IssuedQty': issuedQty,
      'ShippedQty': shippedQty,
      'ReturnQty': returnQty,
      'PackingQty': packingQty,
      'Weight': weight,
      'Model': model,
      'Price': price,
      'PlatformFee': platformFee,
      'Warranty': warranty,
      'CreatedBy': createdBy,
      'CreatedDate': createdDate,
      'UpdatedBy': updatedBy,
      'UpdatedDate': updatedDate,
      'IsActive': isActive,
      'Keywords': keywords,
    };
  }

  static StockInsertModel fromJsonString(String jsonString) =>
      StockInsertModel.fromJson(json.decode(jsonString));

  String toJsonString() => json.encode(toJson());
}
