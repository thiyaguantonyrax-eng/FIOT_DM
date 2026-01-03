// providers/vendor_dashboard_provider.dart

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../Models/Vendor/VendorDashboardResponse.dart';
import '../Services/api_service.dart';

// Dio Provider
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));
  return dio;
});

// Service Provider
final vendorDashboardProvider =
FutureProvider.family<VendorDashboardResponse, int>((ref, vendorId) async {
  final api = ref.watch(apiProvider);
  return api.getVendorDashboard(vendorId: vendorId);
});

// Dashboard Data Provider


// State Notifier for managing vendorId
class VendorIdNotifier extends StateNotifier<int> {
  VendorIdNotifier() : super(2); // Default vendorId

  void setVendorId(int id) {
    state = id;
  }
}

final vendorIdProvider = StateNotifierProvider<VendorIdNotifier, int>((ref) {
  return VendorIdNotifier();
});