import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import '../../Models/Admin/admin_Dashboard_Model.dart';
import '../../Services/api_service.dart';

final getAdminDashboardData = FutureProvider.family<RoleBasedDashboardResponse, Tuple2<int, String>>((ref,tuple) async {
  final api = ref.read(apiProvider);
  return await api.getAdminDashboard(
    id: tuple.item1,
    role: tuple.item2,);
});