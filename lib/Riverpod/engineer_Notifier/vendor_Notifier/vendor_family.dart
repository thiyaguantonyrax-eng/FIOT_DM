import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../Models/Engineer/vendors/vendor_Device_Model.dart';
import '../../../Models/Engineer/vendors/vendor_Lists.dart';
import '../../../Models/Engineer/vendors/vendor_Post.dart';
import '../../../Models/Product_buy_Model/product_Buy.dart';
import '../../../Models/Vendor/get_Vendor_Device_Model.dart';
import '../../../Services/api_service.dart';

final getAllVendors = FutureProvider<VendorRootModel>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getVendorList();
});

final getAllVendorsById = FutureProvider.family<VendorRootModel,int>((ref,Id) async {
  final api = ref.read(apiProvider);
  return await api.getVendorListById(userId:Id);
});

final getAllVendorsDevices = FutureProvider<VendorDeviceResponse>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getVendorDeviceList();
});

final getAllVendorDevicesRegister = FutureProvider<DeviceApprovalRoot>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getAllVendorDevicesRegister1();
});

final getAllProductDevices = FutureProvider<ProductCatalogResponse>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getProductDeviceList();
});