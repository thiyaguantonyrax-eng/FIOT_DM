import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Models/User/update_Registration.dart';
import '../../Services/api_service.dart';

final updateUserNotifier = StateNotifierProvider<UpdateUserProvider, RegisterOTPState>((ref) {
  return UpdateUserProvider(ref);
});

class UpdateUserProvider extends StateNotifier<RegisterOTPState> {
  Ref ref;

  UpdateUserProvider(this.ref)
      : super(RegisterOTPState(false, const AsyncLoading(), 'initial'));

  updateUser(UserModel userModel) async {
    state = _loading();
    final data = await ref.read(apiProvider)
        .updateUser(user: userModel);
    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  RegisterOTPState _dataState(String entity) {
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
  AsyncValue<String> id;
  String error;

  RegisterOTPState(this.isLoading,this.id, this.error);


}
