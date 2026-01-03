import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Models/systemIntegrator/client_Registration.dart';
import '../../Models/systemIntegrator/system_Integrator_Assign.dart';
import '../../Models/systemIntegrator/system_Integrator_Registation_Model.dart';
import '../../Models/systemIntegrator/system_Integrator_Registration.dart';
import '../../Services/api_service.dart';

final SystemIntegConfigNotifier = StateNotifierProvider<SystemConfigProvider, UserState>((ref) {
  return SystemConfigProvider(ref);
});

class SystemConfigProvider extends StateNotifier<UserState> {

  Ref ref;

  SystemConfigProvider(this.ref) : super(UserState(false, const AsyncLoading(), 'initial'));

  AddSystemConfig(ClientAssign systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddSystemConfig(Alertconfig: systemconfig);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  SystemIntegratorRegister(SystemIntegratorPost systemconfigregis) async {
    state = _loading();
    final data = await ref.read(apiProvider).SystemConfigRegister(Alertconfig: systemconfigregis);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  ClientRegister(UserRequest systemconfigregis) async {
    state = _loading();
    final data = await ref.read(apiProvider).ClientRegister(Alertconfig: systemconfigregis);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  SystemIntegratorUpdate(SystemIntegratorPost alertconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).SystemIntegratorUpdate(Alertconfig: alertconfig);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  DeleteIntegrator(int id) async {
    state = _loading();
    final data = await ref.read(apiProvider).SystemIntegratorDelete(integid:id);
    print("SITE DATA == ${data}");
    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  DeleteAssignClient(String id) async {
    state = _loading();
    final data = await ref.read(apiProvider).ClientAssignDelete(integid:id);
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



