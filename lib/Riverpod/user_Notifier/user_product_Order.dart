import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Models/Product_buy_Model/payment_Model.dart';
import '../../Models/Product_buy_Model/product_Buy_Post_Model.dart';
import '../../Models/User/update_Registration.dart';
import '../../Services/api_service.dart';

final ProductOrderNotifier = StateNotifierProvider<ProductOrderProvider, RegisterOTPState>((ref) {
  return ProductOrderProvider(ref);
});

class ProductOrderProvider extends StateNotifier<RegisterOTPState> {
  Ref ref;

  ProductOrderProvider(this.ref) : super(RegisterOTPState(false, const AsyncLoading(), 'initial'));

  productOrder(EkartOrder userModel) async {
    state = _loading();
    final data = await ref.read(apiProvider)
        .productorder(user: userModel);
    if (data != null) {
      state = _dataState(data.toString());
    } else if (data == null) {
      state = _errorState('Timeout');
    }
    return data.toString();
  }

  productPayment(PaymentRequest userModel) async {
    state = _loading();
    final data = await ref.read(apiProvider)
        .razorpay(user: userModel);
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
