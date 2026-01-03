class DeviceInfo {
  final int edgeId;
  final String productName;
  final String productCode;
  final String deviceName;
  final String macId;
  final double price;
  final double integratorShare;
  final double engineerShare;
  final double vendorShare;
  final double adminShare;

  DeviceInfo({
    required this.edgeId,
    required this.productName,
    required this.productCode,
    required this.deviceName,
    required this.macId,
    required this.price,
    required this.integratorShare,
    required this.engineerShare,
    required this.vendorShare,
    required this.adminShare,
  });

  factory DeviceInfo.fromJson(Map<String, dynamic> json) {
    return DeviceInfo(
      edgeId: json['edgeId'] ?? 0,
      productName: json['productName'] ?? '',
      productCode: json['productCode'] ?? '',
      deviceName: json['deviceName'] ?? '',
      macId: json['macId'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      integratorShare: (json['integratorShare'] ?? 0).toDouble(),
      engineerShare: (json['engineerShare'] ?? 0).toDouble(),
      vendorShare: (json['vendorShare'] ?? 0).toDouble(),
      adminShare: (json['adminShare'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'edgeId': edgeId,
    'productName': productName,
    'productCode': productCode,
    'deviceName': deviceName,
    'macId': macId,
    'price': price,
    'integratorShare': integratorShare,
    'engineerShare': engineerShare,
    'vendorShare': vendorShare,
    'adminShare': adminShare,
  };
}
