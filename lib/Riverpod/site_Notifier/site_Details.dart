import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Models/Site/site_Model.dart';
import '../../Services/api_service.dart';

final getSiteListNotifier = FutureProvider.family<List<SiteModel>, String>((ref, id) async {
  return await ref.read(apiProvider).getAllSiteByUserId(userID:id);
});