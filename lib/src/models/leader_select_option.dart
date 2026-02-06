class LeaderSelectOption {
  final int value;
  final String label;
  final String? name;
  final int? calificacion;

  LeaderSelectOption({
    required this.value,
    required this.label,
    this.name,
    this.calificacion,
  });

  factory LeaderSelectOption.fromJson(Map<String, dynamic> json) => LeaderSelectOption(
        value: (json['value'] as num).toInt(),
        label: (json['label'] ?? '').toString(),
        name: json['name']?.toString(),
        calificacion: json['calificacion'] is num ? (json['calificacion'] as num).toInt() : null,
      );
}

