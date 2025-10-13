import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Models/Engineer/component_Model.dart';
import '../../Models/Engineer/edge_Device_Model.dart';
import '../../Services/api_service.dart';

final getEdgeComponents = FutureProvider<PostComponentsPayload>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getEdgeComponents();
});

final getEdgeDevice = FutureProvider<DevicesPayload>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getAddEdge();
});