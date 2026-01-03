// ReportsProviders.dart - Riverpod Providers for All Reports

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../Helper/helper.dart';
import '../ReportModel/ReportModels.dart';


// Assuming you have an API service
// Replace with your actual API service import
// import '../../../Services/api_service.dart';

// ==================== DEVICE REGISTRATION STATUS REPORT PROVIDER ====================
final deviceRegistrationReportProvider = FutureProvider.autoDispose.family<DeviceRegistrationReportResponse, int>((ref, vendorId) async {
  ref.watch(deviceRegistrationRefreshProvider);
  
  // Replace with actual API call
  // final api = ref.read(apiProvider);
  // final response = await api.GetReportRegistratedDevicesByStatus(vendorId);
  // return DeviceRegistrationReportResponse.fromJson(response);
  
  throw UnimplementedError('Replace with actual API call to GetReportRegistratedDevicesByStatus');
});

// ==================== ORDER STATUS REPORT PROVIDER ====================
final orderStatusReportProvider = FutureProvider.autoDispose.family<OrderStatusReportResponse, int>((ref, vendorId) async {
  ref.watch(orderStatusRefreshProvider);
  
  // Replace with actual API call
  // final api = ref.read(apiProvider);
  // final response = await api.GetVendorOrderStatusReport(vendorId);
  // return OrderStatusReportResponse.fromJson(response);
  
  throw UnimplementedError('Replace with actual API call to GetVendorOrderStatusReport');
});

// ==================== SUBSCRIPTION REPORT PROVIDER ====================
final subscriptionReportProvider = FutureProvider.autoDispose.family<SubscriptionReportResponse, int>((ref, vendorId) async {
  ref.watch(subscriptionRefreshProvider);
  
  // Replace with actual API call
  // final api = ref.read(apiProvider);
  // final response = await api.GetReportSubscriptionByStatus(vendorId);
  // return SubscriptionReportResponse.fromJson(response);
  
  throw UnimplementedError('Replace with actual API call to GetReportSubscriptionByStatus');
});

// ==================== STOCK REPORT PROVIDER ====================
final stockReportProvider = FutureProvider.autoDispose.family<StockReportResponse, int>((ref, vendorId) async {
  ref.watch(stockRefreshProvider);
  
  // Replace with actual API call
  // final api = ref.read(apiProvider);
  // final response = await api.GetReportStock(vendorId);
  // return StockReportResponse.fromJson(response);
  
  throw UnimplementedError('Replace with actual API call to GetReportStock');
});

// ==================== DEVICE LIVE REPORT PROVIDER ====================
final deviceLiveReportProvider = FutureProvider.autoDispose.family<DeviceLiveReportResponse, int>((ref, vendorId) async {
  ref.watch(deviceLiveRefreshProvider);
  
  // Replace with actual API call
  // final api = ref.read(apiProvider);
  // final response = await api.GetDeviceLiveReport(vendorId);
  // return DeviceLiveReportResponse.fromJson(response);
  
  throw UnimplementedError('Replace with actual API call to GetDeviceLiveReport');
});

// ==================== REFRESH PROVIDERS ====================
final deviceRegistrationRefreshProvider = StateProvider.autoDispose<int>((ref) => 0);
final orderStatusRefreshProvider = StateProvider.autoDispose<int>((ref) => 0);
final subscriptionRefreshProvider = StateProvider.autoDispose<int>((ref) => 0);
final stockRefreshProvider = StateProvider.autoDispose<int>((ref) => 0);
final deviceLiveRefreshProvider = StateProvider.autoDispose<int>((ref) => 0);
