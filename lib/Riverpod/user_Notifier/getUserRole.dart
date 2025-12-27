import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Models/User/update_Registration.dart';
import '../../Models/rolebyuser.dart';
import '../../Services/api_service.dart';

final getUserRoleNotifier = StateNotifierProvider<GetUserRoleProvider, RegisterOTPState>((ref) {
  return GetUserRoleProvider(ref);
});

class GetUserRoleProvider extends StateNotifier<RegisterOTPState> {
  Ref ref;

  GetUserRoleProvider(this.ref)
      : super(RegisterOTPState(false, const AsyncLoading(), 'initial'));

  getUserRole(String mobileNo) async {
    state = _loading();
    final data = await ref.read(apiProvider)
        .getUserRole(mNo: mobileNo);
    if (data != null) {
      state = _dataState(data);
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data;
  }

  RegisterOTPState _dataState(RoleResponse entity) {
    return RegisterOTPState(false, AsyncData(entity), '');
  }

  RegisterOTPState _loading() {
    print(state);
    //print(state.id);
    return RegisterOTPState(true, state.id, '');
  }

  RegisterOTPState _errorState(String errMsg) {
    return RegisterOTPState(false, state.id, errMsg);
  }

}

class RegisterOTPState {
  bool isLoading;
  AsyncValue<RoleResponse> id;
  String error;

  RegisterOTPState(this.isLoading,this.id, this.error);


}
