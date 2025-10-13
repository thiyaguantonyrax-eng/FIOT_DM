class ClientAssign {
  final int clientAssignId;
  final int integratorId;
  final List<Client> clients;
  final bool isActive;

  ClientAssign({
    required this.clientAssignId,
    required this.integratorId,
    required this.clients,
    required this.isActive,
  });

  factory ClientAssign.fromJson(Map<String, dynamic> json) {
    return ClientAssign(
      clientAssignId: json['ClientAssignId'] ?? 0,
      integratorId: json['IntegratorId'] ?? 0,
      clients: (json['Clients'] as List<dynamic>?)
          ?.map((e) => Client.fromJson(e))
          .toList() ??
          [],
      isActive: json['IsActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ClientAssignId': clientAssignId,
      'IntegratorId': integratorId,
      'Clients': clients.map((e) => e.toJson()).toList(),
      'IsActive': isActive,
    };
  }
}

class Client {
  final int clientId;
  final DateTime? createdDate;
  final DateTime? updatedDate;
  final DateTime? assignDate;

  Client({
    required this.clientId,
    this.createdDate,
    this.updatedDate,
    this.assignDate,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      clientId: json['ClientId'] ?? 0,
      createdDate: json['CreatedDate'] != null
          ? DateTime.parse(json['CreatedDate'])
          : null,
      updatedDate: json['UpdatedDate'] != null
          ? DateTime.parse(json['UpdatedDate'])
          : null,
      assignDate: json['AssignDate'] != null
          ? DateTime.parse(json['AssignDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ClientId': clientId,
      'CreatedDate': createdDate?.toIso8601String(),
      'UpdatedDate': updatedDate?.toIso8601String(),
      'AssignDate': assignDate?.toIso8601String(),
    };
  }
}
