import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import '../../Models/Device/Device_Suscription_Model.dart';
import '../../Models/Device/SNMP_Device_Model.dart';
import '../../Models/Engineer/all_Product_Models/device_Stock_Model.dart';
import '../../Models/Engineer/all_Product_Models/get_All_Order_Model.dart';
import '../../Models/Engineer/all_Product_Models/get_Shipping_List_Model.dart';
import '../../Models/Engineer/component_Model.dart';
import '../../Models/Engineer/edge_Device_Model.dart';
import '../../Models/Engineer/engineer_Report_Model.dart';
import '../../Models/Engineer/getAllEngineer.dart';
import '../../Models/Engineer/home_Appliances_Model.dart';
import '../../Models/all_Edge_Device_Cost.dart';
import '../../Models/subscription/subscription_Model.dart';
import '../../Services/api_service.dart';

final getEdgeComponents = FutureProvider<PostComponentsPayload>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getEdgeComponents();
});

final getEdgeDevice = FutureProvider<DevicesPayload>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getAddEdge();
});

final getAllEdgeDeviceCost = FutureProvider<DeviceResponseTotalCost>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getAddEdgeDeviceCost();
});

final getAllEngineer = FutureProvider<EngineerResponse>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getAllEngineer();
});

final getReportByRoleId = FutureProvider.family<List<DeviceInfo>, Tuple2<String, String>>((ref, arg) async {
  final roleId = (arg.item1).toString();
  final role   = (arg.item2).toString();
  final api = ref.read(apiProvider);
  return api.engineerReport(id: roleId, role: role);
});

final getReportByRoles = FutureProvider<List<DeviceInfo>>((ref) async {
  final api = ref.read(apiProvider);
  return api.AdminReport();
});

final GetAllSnmp = FutureProvider<SnmpDevicePostModel>((ref) async {
  final api = ref.read(apiProvider);
  return api.getAllSnmpDevice();
});

final GetAllAppliances = FutureProvider<ApplianceResponse>((ref) async {
  final api = ref.read(apiProvider);
  return api.getAllAppliances();
});

final getSubcriptionById = FutureProvider.family<SubscriptionRoot,int>((ref,id) async {
  final api = ref.read(apiProvider);
  return api.getSubscriptionById(id: id);
});

final GetAllProductList = FutureProvider<GetAllProductModelResponse>((ref) async {
  final api = ref.read(apiProvider);
  return api.getAllProductList();
});

final GetAllOrderList = FutureProvider<EkartOrderListResponse>((ref) async {
  final api = ref.read(apiProvider);
  return api.getAllOrderList();
});

final getOrderDetailsByOrderId = FutureProvider.family<String, String>((ref, id) async {
  return await ref.read(apiProvider).getOrderByOrderId(orderId:id);
});

final getShippingListById = FutureProvider.family<StockShippingListResponse, String>((ref, id) async {
  return await ref.read(apiProvider).getShippingListById(userId:id);
});


