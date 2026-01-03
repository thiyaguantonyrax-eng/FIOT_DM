import 'package:fiotplatform_web/Models/edge_Device_Cost.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Models/Device/SNMP_Device_Model.dart';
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

  UpdateEngineerComponent(Component comid) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateEngineerComponent(Alertconfig: comid);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  DeleteComponent(int comid) async {
    state = _loading();
    final data = await ref.read(apiProvider).DeleteComponent(Alertconfig: comid);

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

  UpdateEdgeDevice(EdgeDeviceModel systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateEdgeDevice(Alertconfig: systemconfig);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  AddSnmpDevice(SnmpDevicePostModel systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddSnmpDevice(Alertconfig: systemconfig);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  DeleteEdgeDevice(int edgeid) async {
    state = _loading();
    final data = await ref.read(apiProvider).DeleteEdgeDevice(Alertconfig: edgeid);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  AddDeviceCost(DeviceCost systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddDeviceCost(Alertconfig: systemconfig);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  UpdateDeviceCost(DeviceCost systemconfig) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateDeviceCost(Alertconfig: systemconfig);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  UpdateStock({required int productId, required int stockQty, required int minQty}) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateStockCount(productId: productId, stockQty: stockQty, minQty: minQty);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  UpdateOrder({required int ekartId, required int shippingDays, required String newStatus}) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateOrder(productId: ekartId, stockQty: shippingDays, minQty: newStatus);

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



