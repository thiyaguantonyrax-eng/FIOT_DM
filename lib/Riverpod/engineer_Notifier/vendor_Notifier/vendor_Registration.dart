import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../Models/Engineer/vendors/vendor_Device_Model.dart';
import '../../../Models/Engineer/vendors/vendor_Device_Register_Model.dart';
import '../../../Models/Engineer/vendors/vendor_Post.dart';
import '../../../Services/api_service.dart';

final VendorNotifier = StateNotifierProvider<VendorProvider, UserState>((ref) {
  return VendorProvider(ref);
});

class VendorProvider extends StateNotifier<UserState> {

  Ref ref;

  VendorProvider(this.ref) : super(UserState(false, const AsyncLoading(), 'initial'));

  AddVendor(VendorPostModel systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddVendorRegistration(Alertconfig: systemconfig);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  UpdateVendor(VendorPostModel systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).VendorUpdate(Alertconfig: systemconfig);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  DeleteVendor(int id) async {
    state = _loading();
    final data = await ref.read(apiProvider).VendorDelete(integid:id);
    print("SITE DATA == ${data}");
    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  AddVendorDevice(VendorDevice systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddVendorDevice(Alertconfig: systemconfig);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }
  DeleteVendorDeviceRegis(int deviceId, bool isActive) async {
    state = _loading();
    final data = await ref.read(apiProvider).DeleteVendorDeviceRegister(
        deviceId: deviceId,
        isActive: isActive
    );

    print("DELETE VENDOR DEVICE REGISTRATION == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  AddVendorDeviceRegis(VendorDeviceRegistration systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddVendorDeviceRegister(config: systemconfig);  // ✅ FIXED

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  // ✅ FIXED: Changed parameter name from Alertconfig to config
  UpdateVendorDeviceRegis(VendorDeviceRegistration systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateVendorDeviceRegister(config: systemconfig);  // ✅ FIXED

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }
  UpdateVendorDevice(VendorDevice systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateVendorDevice(Alertconfig: systemconfig);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  UserState _dataState(String entity) {
    return UserState(false, AsyncData(entity), '');
  }

  UserState _loading() {
    return UserState(true, state.id, '');
  }

  UserState _errorState(String errMsg) {
    return UserState(false, state.id, errMsg);
  }

}

class UserState {

  bool isLoading;
  AsyncValue<String> id;
  String error;

  UserState(this.isLoading,this.id, this.error);

}



