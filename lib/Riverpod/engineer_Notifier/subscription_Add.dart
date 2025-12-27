import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Models/Device/Device_Suscription_Model.dart';
import '../../Models/Device/trend_Config_Model.dart';
import '../../Models/Engineer/engineer_Registration.dart';
import '../../Models/Engineer/home_Appliances_Model.dart';
import '../../Services/api_service.dart';

final SubscriptionAddNotifier = StateNotifierProvider<SubscriptionAddProvider, UserState>((ref) {
  return SubscriptionAddProvider(ref);
});

class SubscriptionAddProvider extends StateNotifier<UserState> {

  Ref ref;

  SubscriptionAddProvider(this.ref) : super(UserState(false, const AsyncLoading(), 'initial'));

  AddSubscrition(EdgeSubscriptionModel engineerreg) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddSubcription(EngineerRegis: engineerreg);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  updateSubscription(EdgeSubscriptionModel engineerreg) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateSubcription(EngineerRegis: engineerreg);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  AddDeviceTrends(TrendConfigModel engineerreg) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddDeviceTrend(EngineerRegis: engineerreg);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  AddHomeAppliances(ApplianceModel engineerreg) async {
    state = _loading();
    final data = await ref.read(apiProvider).AddHomeAppliances(EngineerRegis: engineerreg);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  UpdateHomeAppliances(ApplianceModel engineerreg) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateHomeAppliances(EngineerRegis: engineerreg);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  DeleteHomeAppliances(int engineerreg) async {
    state = _loading();
    final data = await ref.read(apiProvider). DeleteHomeAppliances(EngineerRegis: engineerreg);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  UpdateShippingDate(order,shippingDays) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateShippingDate(OrderID: order,ShippingDays: shippingDays);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  ShippingRejected(order,shippingRemark) async {
    state = _loading();
    final data = await ref.read(apiProvider).ShippingRejected(OrderID: order,ShippingRejected: shippingRemark);

    print("SITE DATA == ${data}");

    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  delivery(order,shippingRemark) async {
    state = _loading();
    final data = await ref.read(apiProvider).UpdateDelivery(OrderID: order,remark: shippingRemark);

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



