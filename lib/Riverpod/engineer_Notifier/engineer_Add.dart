import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Models/Engineer/component_Model.dart';
import '../../Models/Engineer/edge_Device_Model.dart' hide Component;
import '../../Services/api_service.dart';

final EngineerNotifier = StateNotifierProvider<EngineerProvider, UserState>((ref) {
  return EngineerProvider(ref);
});

class EngineerProvider extends StateNotifier<UserState> {

  Ref ref;

  EngineerProvider(this.ref) : super(UserState(false, const AsyncLoading(), 'initial'));

  AddEngineerComponent(Component systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddEngineerComponent(Alertconfig: systemconfig);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  AddEdgeDevice(EdgeDeviceModel systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddEdgeDevice(Alertconfig: systemconfig);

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



