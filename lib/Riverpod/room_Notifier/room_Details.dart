import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Models/Device/DeviceAlert_Model.dart';
import '../../Models/Device/DeviceEvent_Model.dart';
import '../../Models/Device/device_Model.dart';
import '../../Models/Room/room_Model.dart';
import '../../Services/api_service.dart';

///Room
final getAllRoomNotifier = FutureProvider.family<List<RoomModel>, String>((ref, id) async {
  return await ref.read(apiProvider).allRoomByUser(userId:id);
});

///Device
final getAllDevicesByUser = FutureProvider.family<DeviceResponse, String>((ref, id) async {
  final api = ref.read(apiProvider);
  return await api.getAllDeviceByUserId(id);
});

final getAllDevices = FutureProvider.family<DeviceResponse, String>((ref, id) async {
  final api = ref.read(apiProvider);
  return await api.getAllDevice(id);
});

final getDeviceByDeviceIdNotifier =
FutureProvider.family<String, String>((ref, id) async {
  return await ref.read(apiProvider).getDeviceByDeviceId(id);
});

final getTrendByMac = FutureProvider.family<String, String>((ref, id) async {
  return await ref.read(apiProvider).getTrendData(id);
});

final getDevicesAlertsByUser = FutureProvider.family<AlertResponse, String>((ref, id) async {
  final api = ref.read(apiProvider);
  return await api.getDeviceAlertsByUserId(id);
});

final getDevicesEventsByUser = FutureProvider.family<GetDeviceEventModel, String>((ref, id) async {
  final api = ref.read(apiProvider);
  return await api.getDeviceEventsByUserId(id);
});