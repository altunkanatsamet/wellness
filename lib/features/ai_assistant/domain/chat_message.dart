enum ChatSender { user, assistant }

/// Bir plan içindeki tek öğe (egzersiz hareketi veya öğün).
class PlanItem {
  final String name;
  final String? time; // "SS:DD" veya null (saatsiz)
  final int? kcal; // yalnızca diyet planında dolu olabilir
  final String? note;

  PlanItem({required this.name, this.time, this.kcal, this.note});

  factory PlanItem.fromMap(Map map) => PlanItem(
        name: map['name']?.toString() ?? '',
        time: map['time']?.toString(),
        kcal: (map['kcal'] as num?)?.round(),
        note: map['note']?.toString(),
      );
}

class PlanDay {
  final int day; // 1 tabanlı; bugün = 1
  final String? title;
  final List<PlanItem> items;

  PlanDay({required this.day, this.title, required this.items});

  factory PlanDay.fromMap(Map map) => PlanDay(
        day: (map['day'] as num?)?.round() ?? 1,
        title: map['title']?.toString(),
        items: (map['items'] as List? ?? [])
            .whereType<Map>()
            .map(PlanItem.fromMap)
            .where((i) => i.name.isNotEmpty)
            .toList(),
      );
}

/// Gemini'nin ürettiği yapılandırılmış spor/diyet planı.
class ChatPlan {
  final String type; // 'workout_plan' | 'diet_plan'
  final String title;
  final List<PlanDay> days;

  ChatPlan({required this.type, required this.title, required this.days});

  bool get isWorkout => type == 'workout_plan';

  factory ChatPlan.fromMap(Map map) => ChatPlan(
        type: map['type']?.toString() ?? 'workout_plan',
        title: map['title']?.toString() ?? 'Plan',
        days: (map['days'] as List? ?? [])
            .whereType<Map>()
            .map(PlanDay.fromMap)
            .where((d) => d.items.isNotEmpty)
            .toList(),
      );
}

class ChatMessage {
  final String id;
  final String text;
  final ChatSender sender;
  final DateTime dateTime;

  /// Dolu ise bu mesaj bir plan kartı olarak render edilir (metin balonuyla birlikte).
  final ChatPlan? plan;

  ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.dateTime,
    this.plan,
  });
}
