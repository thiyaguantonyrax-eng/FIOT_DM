import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Services/api_service.dart';

final getUserByMobNotifier = StateNotifierProvider<GetUserByMobProvider, GetUserByMobState>((ref) {
  return GetUserByMobProvider(ref);
});

class GetUserByMobProvider extends StateNotifier<GetUserByMobState> {

  Ref ref;

  GetUserByMobProvider(this.ref) : super(GetUserByMobState(false, const AsyncLoading(), 'initial'));

  getUserByMobile(String mobileNo) async {
    state = _loading();
    final data = await ref.read(apiProvider).getUserByMobile(mobileNo);
    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  GetUserByMobState _dataState(String entity) {
    return GetUserByMobState(false, AsyncData(entity), '');
  }

  GetUserByMobState _loading() {
    print(state);
    //print(state.id);
    return GetUserByMobState(true, state.id, '');
  }

  GetUserByMobState _errorState(String errMsg) {
    return GetUserByMobState(false, state.id, errMsg);
  }

}


class GetUserByMobState {
  bool isLoading;
  AsyncValue<String> id;
  String error;

  GetUserByMobState(this.isLoading,this.id, this.error);


}
