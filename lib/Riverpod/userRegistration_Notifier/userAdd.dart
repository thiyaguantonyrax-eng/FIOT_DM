
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Models/User/userRegistrationModel.dart';
import '../../Services/api_service.dart';


final addUserNotifier = StateNotifierProvider<AddUserProvider, AddUserState>((ref) {
  return AddUserProvider(ref);
});

class AddUserProvider extends StateNotifier<AddUserState> {

  Ref ref;

  AddUserProvider(this.ref): super(AddUserState(false, const AsyncLoading(), 'initial'));

  addUser(UserModelRegis registerUser) async {
    state = _loading();
    final data = await ref.read(apiProvider)
        .createUser(user: registerUser);
    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  AddUserState _dataState(String entity) {
    return AddUserState(false, AsyncData(entity), '');
  }

  AddUserState _loading() {
    print(state);
    //print(state.id);
    return AddUserState(true, state.id, '');
  }

  AddUserState _errorState(String errMsg) {
    return AddUserState(false, state.id, errMsg);
  }

}


class AddUserState {
  bool isLoading;
  AsyncValue<String> id;
  String error;

  AddUserState(this.isLoading,this.id, this.error);


}
