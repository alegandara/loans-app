import 'customer.dart';

class Group {
  int? id;
  String? name;
  int? leaderId;
  String? leaderName;
  bool? isActive;
  int? customersCount;
  List<Customer>? customers;
  DateTime? createdAt;
  DateTime? updatedAt;

  Group({
    this.id,
    this.name,
    this.leaderId,
    this.leaderName,
    this.isActive,
    this.customersCount,
    this.customers,
    this.createdAt,
    this.updatedAt,
  });

  static bool? _parseBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().trim().toLowerCase();
    if (s == 'true' || s == '1' || s == 'yes' || s == 'si') return true;
    if (s == 'false' || s == '0' || s == 'no') return false;
    return null;
  }

  factory Group.fromJson(Map<String, dynamic> json) {
    final leader = json['leader'];
    final customersRaw = json['customers'];
    List<Customer>? customers;
    if (customersRaw is List) {
      customers = customersRaw
          .whereType<Map>()
          .map((e) => Customer.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    return Group(
      id: json["id"],
      name: json["name"],
      leaderId: json["leader_id"] ?? json["leaderId"],
      leaderName: leader is Map ? (leader['name']?.toString()) : null,
      isActive: _parseBool(json["is_active"] ?? json["isActive"]),
      customersCount: json['customers_count'] is num ? (json['customers_count'] as num).toInt() : null,
      customers: customers,
      createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
      updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "leader_id": leaderId,
    "is_active": isActive,
    "customers_count": customersCount,
    if (customers != null) "customers": customers!.map((c) => c.toJson()).toList(),
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };

  /// JSON para requests (POST/PUT) según `CRUD-GRUPOS.md`
  Map<String, dynamic> toRequestJson({List<int>? customerIds}) => {
        "name": name,
        "leader_id": leaderId, // puede ser null
        "is_active": isActive ?? true,
        if (customerIds != null) "customers": customerIds,
      };

  @override
  String toString() {
    return 'Group(id: $id, name: $name, leaderId: $leaderId)';
  }
}
