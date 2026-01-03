import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../Services/api_service.dart';

final registrationOTPNotifier =
StateNotifierProvider<registrationOTPProvider, RegisterOTPState>((ref) {
  return registrationOTPProvider(ref);
});

class registrationOTPProvider extends StateNotifier<RegisterOTPState> {
  Ref ref;

  registrationOTPProvider(this.ref) : super(RegisterOTPState(false, const AsyncLoading(), 'initial'));

  sendRegisterOTP(var mobileNo) async {
    state = _loading();
    final data = await ref.read(apiProvider).getOtpByMobile(mobileNo: mobileNo);
    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  sendOtpForgotPassword(var userId,var flg) async {
    state = _loading();
    final data = await ref.read(apiProvider)
        .sendOtpForgotPassword(userId: userId, flg: flg);
    state = _dataState(data.toString());
    return data.toString();
  }

  RegisterOTPState _dataState(String entity) {
    return RegisterOTPState(false, AsyncData(entity), '');
  }

  RegisterOTPState _loading() {

    return RegisterOTPState(true, state.id, '');
  }

  RegisterOTPState _errorState(String errMsg) {
    return RegisterOTPState(false, state.id, errMsg);
  }

}

class RegisterOTPState {

  bool isLoading;
  AsyncValue<String> id;
  String error;

  RegisterOTPState(this.isLoading,this.id, this.error);

}
