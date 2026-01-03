import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Services/api_service.dart';

final memberLoginNotifier =
StateNotifierProvider<MemberLoginProvider, LoginState>((ref) {
  return MemberLoginProvider(ref);
});

class MemberLoginProvider extends StateNotifier<LoginState> {

  Ref ref;

  MemberLoginProvider(this.ref)
      : super(LoginState(false, const AsyncLoading(), 'initial'));

  loginMember(var mobileNo,var cMobileNo,var password,var mobileKey) async {
    state = _loading();
    final data = await ref.read(apiProvider).MemberLogin(mobileNo,cMobileNo,password,mobileKey);
    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  LoginState _dataState(String entity) {
    return LoginState(false, AsyncData(entity), '');
  }

  LoginState _loading() {
    return LoginState(true, state.id, '');
  }

  LoginState _errorState(String errMsg) {
    return LoginState(false, state.id, errMsg);
  }
}

class LoginState {

  bool isLoading;
  AsyncValue<String> id;
  String error;

  LoginState(this.isLoading,this.id, this.error);

}


