class WeightEntry {
  final String id;
  final DateTime date;
  final double weightKg;
  final double? waistCm;
  final double? muscleRatePercent;
  final double? fatRatePercent;
  final String? photoPath;

  WeightEntry({
    required this.id,
    required this.date,
    required this.weightKg,
    this.waistCm,
    this.muscleRatePercent,
    this.fatRatePercent,
    this.photoPath,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.toIso8601String(),
        'weightKg': weightKg,
        'waistCm': waistCm,
        'muscleRatePercent': muscleRatePercent,
        'fatRatePercent': fatRatePercent,
        'photoPath': photoPath,
      };

  factory WeightEntry.fromMap(Map map) => WeightEntry(
        id: map['id'] as String,
        date: DateTime.parse(map['date'] as String),
        weightKg: (map['weightKg'] as num).toDouble(),
        waistCm: (map['waistCm'] as num?)?.toDouble(),
        muscleRatePercent: (map['muscleRatePercent'] as num?)?.toDouble(),
        fatRatePercent: (map['fatRatePercent'] as num?)?.toDouble(),
        photoPath: map['photoPath'] as String?,
      );
}
