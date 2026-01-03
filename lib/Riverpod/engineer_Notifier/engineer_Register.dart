import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Models/Engineer/engineer_Registration.dart';
import '../../Services/api_service.dart';

final EngineerRegisterNotifier = StateNotifierProvider<EngineerRegisterProvider, UserState>((ref) {
  return EngineerRegisterProvider(ref);
});

class EngineerRegisterProvider extends StateNotifier<UserState> {

  Ref ref;

  EngineerRegisterProvider(this.ref) : super(UserState(false, const AsyncLoading(), 'initial'));

  AddEngineer(Engineer engineerreg) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddEngineer(EngineerRegis: engineerreg);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  UpdateEngineer(Engineer engineerreg) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateEngineer(EngineerRegis: engineerreg);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  DeleteEnginner(int id) async {
    state = _loading();
    final data = await ref.read(apiProvider).EnginnerDelete(integid:id);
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



