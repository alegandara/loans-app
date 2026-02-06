class Period {
  int? id;
  String? name;
  int? days;
  DateTime? createdAt;
  DateTime? updatedAt;

  Period({
    this.id,
    this.name,
    this.days,
    this.createdAt,
    this.updatedAt,
  });

  factory Period.fromJson(Map<String, dynamic> json) => Period(
    id: json["id"],
    name: json["name"],
    days: json["days"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "days": days,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };

  @override
  String toString() {
    return 'Period(id: $id, name: $name, days: $days)';
  }
}
