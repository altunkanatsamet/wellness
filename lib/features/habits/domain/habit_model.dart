class HabitModel {
  final String id;
  final String title;
  final String icon; // material icon name key, mapped in UI
  final int targetPerWeek; // kaç gün/hafta hedeflendiği
  final DateTime createdAt;

  HabitModel({
    required this.id,
    required this.title,
    this.icon = 'check',
    this.targetPerWeek = 7,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'icon': icon,
        'targetPerWeek': targetPerWeek,
        'createdAt': createdAt.toIso8601String(),
      };

  factory HabitModel.fromMap(Map map) => HabitModel(
        id: map['id'] as String,
        title: map['title'] as String,
        icon: map['icon'] as String? ?? 'check',
        targetPerWeek: map['targetPerWeek'] as int? ?? 7,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}

class HabitCompletion {
  final String id;
  final String habitId;
  final DateTime date;

  HabitCompletion({required this.id, required this.habitId, required this.date});

  Map<String, dynamic> toMap() => {'id': id, 'habitId': habitId, 'date': date.toIso8601String()};

  factory HabitCompletion.fromMap(Map map) => HabitCompletion(
        id: map['id'] as String,
        habitId: map['habitId'] as String,
        date: DateTime.parse(map['date'] as String),
      );
}
