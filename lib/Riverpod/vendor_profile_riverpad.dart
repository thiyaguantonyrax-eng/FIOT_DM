import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../Models/Vendor/vendor_model.dart';
import '../Services/api_service.dart';

// State for vendor profile
class VendorProfileState {
  final VendorProfileData? data;
  final bool isLoading;
  final String? error;

  VendorProfileState({
    this.data,
    this.isLoading = false,
    this.error,
  });

  VendorProfileState copyWith({
    VendorProfileData? data,
    bool? isLoading,
    String? error,
  }) {
    return VendorProfileState(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Notifier for vendor profile
class VendorProfileNotifier extends StateNotifier<VendorProfileState> {
  final DioClient _apiService;

  VendorProfileNotifier(this._apiService) : super(VendorProfileState());

  Future<void> fetchVendorProfile(int vendorId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiService.getVendorById(vendorId: vendorId);
      state = VendorProfileState(
        data: response.data,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = VendorProfileState(
        data: null,
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Provider
final vendorProfileProvider = StateNotifierProvider<VendorProfileNotifier, VendorProfileState>((ref) {
  final apiService = ref.watch(apiProvider);
  return VendorProfileNotifier(apiService);
});