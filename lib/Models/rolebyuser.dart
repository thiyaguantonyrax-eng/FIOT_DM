// --- Role API shapes ---
class RoleResponse {
  final String jsonId;
  final String userId;
  final List<RoleItem> data;

  RoleResponse({required this.jsonId, required this.userId, required this.data});

  factory RoleResponse.fromJson(Map<String, dynamic> j) {
    final list = (j['Data'] as List? ?? [])
        .map((e) => RoleItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return RoleResponse(
      jsonId: (j['JsonId'] ?? '').toString(),
      userId: (j['UserId'] ?? '').toString(),
      data: list,
    );
  }
}

class RoleItem {
  final int id;
  final String role; // e.g. "Customer", "Vendor", etc.

  RoleItem({required this.id, required this.role});

  factory RoleItem.fromJson(Map<String, dynamic> j) =>
      RoleItem(id: (j['Id'] ?? 0) as int, role: (j['Role'] ?? '').toString());
}
