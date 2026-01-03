import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Models/systemIntegrator/integrator_Model.dart';
import '../../Models/systemIntegrator/subscription_System_Integrator.dart';
import '../../Models/systemIntegrator/system_Integrator_Dashboard.dart';
import '../../Models/systemIntegrator/system_Integrator_Model.dart';
import '../../Services/api_service.dart';

final getSystemIntegratorNotifier = FutureProvider.family<List<IntegratorData>,int>((ref,id) async {
  return await ref.read(apiProvider).getSystemIntegrator(systemInteg:id);
});

final getSystemIntegratorAllNotifier = FutureProvider<List<SystemIntegratorModel>>((ref) async {
  return await ref.read(apiProvider).getSystemIntegratorAll();
});

final getSystemIntegratorByEngineerNotifier = FutureProvider.family<List<SystemIntegratorModel>,int>((ref,id) async {
  return await ref.read(apiProvider).getSystemIntegratorEngineer(integratorid:id);
});

final getSystemIntegratorDashboard = FutureProvider.family<DashboardSummaryResponse,int>((ref,id) async {
  return await ref.read(apiProvider).getSystemIntegratorDashboard(integratorid:id);
});

final getSystemIntegratorByIdNotifier = FutureProvider.family<List<IntegratorData>, String>((ref, id) async {
  return await ref.read(apiProvider).getSystemIntegratorById(integID: id);
});

final getSubscritionNotifier = FutureProvider<List<SubscriptionData>>((ref) async {
  return await ref.read(apiProvider).getSubscritionIntegrator();
});

final getSubscritionByIdNotifier = FutureProvider<List<SubscriptionData>>((ref) async {
  return await ref.read(apiProvider).getSubscritionByIdIntegrator();
});