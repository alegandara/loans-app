class Tax {
  int? id;
  String? name;
  double? percentage;
  bool? isActive;
  DateTime? createdAt;
  DateTime? updatedAt;

  Tax({
    this.id,
    this.name,
    this.percentage,
    this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  static double? _parseDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    final s = v.toString().trim().replaceAll(',', '.');
    return double.tryParse(s);
  }

  static bool? _parseBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().trim().toLowerCase();
    if (s == 'true' || s == '1' || s == 'yes' || s == 'si') return true;
    if (s == 'false' || s == '0' || s == 'no') return false;
    return null;
  }

  factory Tax.fromJson(Map<String, dynamic> json) => Tax(
    id: json["id"],
    name: json["name"],
    percentage: _parseDouble(json["percentage"]),
    isActive: _parseBool(json["is_active"] ?? json["isActive"]),
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "percentage": percentage,
    "is_active": isActive,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };

  /// JSON para requests (POST/PUT) según `API.md`
  Map<String, dynamic> toRequestJson() => {
    "name": name,
    "percentage": percentage,
    if (isActive != null) "is_active": isActive,
  };

  @override
  String toString() {
    return 'Tax(id: $id, name: $name, percentage: $percentage)';
  }
}
