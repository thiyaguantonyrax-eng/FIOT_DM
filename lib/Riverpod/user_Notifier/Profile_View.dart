import 'package:fiotplatform_web/Models/systemIntegrator/system_Integrator_Model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Models/Product_buy_Model/get_Order_ById_Model.dart';
import '../../Services/api_service.dart';

final profileNotifier = FutureProvider.family<String, String>((ref, id) async {
  return await ref.read(apiProvider).profileGetAPI(userId:id);
});

final systemIntegratorProfileNotifier = FutureProvider.family<List<IntegratorData>, String>((ref, id) async {
  return await ref.read(apiProvider).systemIntegratorGetAPI(userId:id);
});

final getOrderByIdNotifier = FutureProvider.family<List<EkartOrder1>, String>((ref, id) async {
  return await ref.read(apiProvider).getOrderByIdAPI(userId:id);
});