import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import '../../Models/trend_Yealy_Model/alert_Trend_Model.dart';
import '../../Models/trend_Yealy_Model/device_Trend_Model.dart';
import '../../Models/trend_Yealy_Model/stock_Trend_Model.dart';
import '../../Models/trend_Yealy_Model/suscrition_Trend_Model.dart';
import '../../Models/trend_Yealy_Model/user_Trend_Model.dart';
import '../../Services/api_service.dart';

final getYearlyUserChartNotifier = FutureProvider.family<UserTrendChartResponse, Tuple3<String, String,String>>((ref, arg) async {
  final roleId = (arg.item1).toString();
  final role   = (arg.item2).toString();
  final year   = (arg.item3).toString();
  final api = ref.read(apiProvider);
  return api.yearlyuserchart(id: roleId, role: role,Year:year);
});

final getYearlyDeviceChartNotifier = FutureProvider.family<DeviceTrendResponse, Tuple3<String, String,String>>((ref, arg) async {
  final roleId = (arg.item1).toString();
  final role   = (arg.item2).toString();
  final year   = (arg.item3).toString();
  final api = ref.read(apiProvider);
  return api.yearlyDevicechart(id: roleId, role: role,Year:year);
});

final getYearlyAlertChartNotifier = FutureProvider.family<AlertsTrendResponse, Tuple3<String, String,String>>((ref, arg) async {
  final roleId = (arg.item1).toString();
  final role   = (arg.item2).toString();
  final year   = (arg.item3).toString();
  final api = ref.read(apiProvider);
  return api.yearlyAlertchart(id: roleId, role: role,Year:year);
});

final getYearlySubscriptionChartNotifier = FutureProvider.family<SubscriptionTrendResponse, Tuple3<String, String,String>>((ref, arg) async {
  final roleId = (arg.item1).toString();
  final role   = (arg.item2).toString();
  final year   = (arg.item3).toString();
  final api = ref.read(apiProvider);
  return api.yearlySubscriptionchart(id: roleId, role: role,Year:year);
});

final getYearlyStockChartNotifier = FutureProvider.family<DeviceCountTrendResponse, int>((ref, arg) async {
  final year   = (arg).toString();
  final api = ref.read(apiProvider);
  return api.yearlyStockchart(Year:year);
});

