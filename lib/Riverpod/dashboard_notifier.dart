import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../Models/User/getAllUser.dart';
import '../Models/deviceDashboardModel.dart';
import '../Models/rolebyuser.dart';
import '../Services/api_service.dart';

final getUserDashboardNotifier = FutureProvider.family<UserDashboardData, String>((ref, id) async {
  return await ref.read(apiProvider).getUserDashboard(userId: id);
});

final getAllUserNotifier = FutureProvider.family<UserResponse,String>((ref, id) async {
  return await ref.read(apiProvider).getAllUsers();
});

final getUserRole = FutureProvider.family<RoleResponse?, String>((ref, id) async {
  return await ref.read(apiProvider).getUserRole(mNo:id);
});