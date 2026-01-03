class PostComponentsPayload {
  final String jsonId;
  final String userId;
  final List<Component> data;

  PostComponentsPayload({
    required this.jsonId,
    required this.userId,
    required this.data,
  });

  factory PostComponentsPayload.fromJson(Map<String, dynamic> json) {
    return PostComponentsPayload(
      jsonId: json['JsonId'] ?? '',
      userId: json['UserId'] ?? '',
      data: (json['Data'] as List<dynamic>? ?? [])
          .map((e) => Component.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'JsonId': jsonId,
    'UserId': userId,
    'Data': data.map((e) => e.toJson()).toList(),
  };
}


class Component {
  final int componentId;
  final String componentName;
  final String sensorUnit;
  final List<dynamic> convertUnit;
  final List<ImageUrl> imageUrl;

  Component({
    required this.componentId,
    required this.componentName,
    required this.sensorUnit,
    required this.convertUnit,
    required this.imageUrl,
  });

  factory Component.fromJson(Map<String, dynamic> json) {
    return Component(
      componentId: json['ComponentId'] ?? 0,
      componentName: json['ComponentName'] ?? '',
      sensorUnit: json['SensorUnit'] ?? '',
      convertUnit: json['ConvertUnit'] ?? [],
      imageUrl: (json['ImageUrl'] as List<dynamic>?)
          ?.map((e) => ImageUrl.fromJson(e))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ComponentId': componentId,
      'ComponentName': componentName,
      'SensorUnit': sensorUnit,
      'ConvertUnit': convertUnit,
      'ImageUrl': imageUrl.map((e) => e.toJson()).toList(),
    };
  }
}

class ImageUrl {
  final String imgUrl;

  ImageUrl({required this.imgUrl});

  factory ImageUrl.fromJson(Map<String, dynamic> json) {
    return ImageUrl(
      imgUrl: json['ImgUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ImgUrl': imgUrl,
    };
  }
}
