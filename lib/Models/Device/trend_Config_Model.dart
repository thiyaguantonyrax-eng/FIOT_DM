class TrendConfigModel {
  final int configId;
  final ConfigData configData;
  final bool isActive;

  TrendConfigModel({
    required this.configId,
    required this.configData,
    required this.isActive,
  });

  factory TrendConfigModel.fromJson(Map<String, dynamic> json) {
    return TrendConfigModel(
      configId: json['ConfigId'] ?? 0,
      configData: ConfigData.fromJson(json['ConfigData'] ?? {}),
      isActive: json['IsActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "ConfigId": configId,
      "ConfigData": configData.toJson(),
      "IsActive": isActive,
    };
  }
}

class ConfigData {
  final String edgeId;
  final String chartType;

  ConfigData({
    required this.edgeId,
    required this.chartType,
  });

  factory ConfigData.fromJson(Map<String, dynamic> json) {
    return ConfigData(
      edgeId: json['EdgeId']?.toString() ?? "",
      chartType: json['ChartType'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "EdgeId": edgeId,
      "ChartType": chartType,
    };
  }
}
