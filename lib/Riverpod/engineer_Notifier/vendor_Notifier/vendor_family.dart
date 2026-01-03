import 'package:fiotplatform_web/Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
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
  // Watch refresh state to trigger reload
  ref.watch(vendorDeviceRefreshProvider);

  final api = ref.read(apiProvider);
  return await api.GetVendorDeviceByVendor();
});
// Provider for getting devices by vendor ID
final getVendorDevicesByVendorIdProvider = FutureProvider.family<DeviceApprovalRoot, int>((ref, vendorId) async {
  return await ref.read(apiProvider).getAllVendorDevicesRegister1();
});
final getAllVendorDevicesRegister = FutureProvider<DeviceApprovalRoot>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getAllVendorDevicesRegister1();
});

final getAllProductDevices = FutureProvider<ProductCatalogResponse>((ref) async {
  final api = ref.read(apiProvider);
  return await api.getProductDeviceList();
});

//sri changes
// Get vendor device by ID
final getVendorDeviceById = FutureProvider.family<VendorDevice?, int>((ref, id) async {
  final api = ref.read(apiProvider);
  return await api.getVendorDeviceById(vendorDeviceId: id);
});

// State provider for managing refresh
final vendorDeviceRefreshProvider = StateProvider<int>((ref) => 0);

// Delete vendor device (returns success message)
final deleteVendorDeviceProvider = FutureProvider.family<String, int>((ref, id) async {
  final api = ref.read(apiProvider);
  final result = await api.deleteVendorDevice(vendorDeviceId: id);
  // Trigger refresh after delete
  ref.read(vendorDeviceRefreshProvider.notifier).state++;
  return result;
});

// Toggle status provider
final toggleVendorDeviceStatusProvider = FutureProvider.family<String, Map<String, dynamic>>((ref, params) async {
  final api = ref.read(apiProvider);
  final result = await api.toggleVendorDeviceStatus(
    vendorDeviceId: params['id'] as int,
    isActive: params['isActive'] as bool,
  );
  // Trigger refresh after status change
  ref.read(vendorDeviceRefreshProvider.notifier).state++;
  return result;
});