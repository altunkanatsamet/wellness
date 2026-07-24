enum TaskPriority { low, medium, high }

enum TaskCategory { work, health, personal, learning, other }

class SubTask {
  final String id;
  final String title;
  final bool done;

  SubTask({required this.id, required this.title, this.done = false});

  SubTask copyWith({String? title, bool? done}) =>
      SubTask(id: id, title: title ?? this.title, done: done ?? this.done);

  Map<String, dynamic> toMap() => {'id': id, 'title': title, 'done': done};

  factory SubTask.fromMap(Map map) => SubTask(
        id: map['id'] as String,
        title: map['title'] as String,
        done: map['done'] as bool? ?? false,
      );
}

class TaskModel {
  final String id;
  final String title;
  final String? note;
  final DateTime date;
  final TaskPriority priority;
  final TaskCategory category;
  final bool done;
  final DateTime? reminderTime;

  /// Görevin tekrarlanacağı haftanın günleri (DateTime.weekday: 1=Pzt … 7=Paz).
  /// Boş küme = tekrar yok. Eski `repeatRule` string'inden migrate edilir.
  final Set<int> repeatDays;

  final List<SubTask> subTasks;
  final bool isAllDay;

  TaskModel({
    required this.id,
    required this.title,
    this.note,
    required this.date,
    this.priority = TaskPriority.medium,
    this.category = TaskCategory.personal,
    this.done = false,
    this.reminderTime,
    this.repeatDays = const {},
    this.subTasks = const [],
    this.isAllDay = true,
  });

  bool get isRepeating => repeatDays.isNotEmpty;

  /// Eski string tabanlı `repeatRule`'u yeni gün kümesine çevirir (geriye dönük
  /// uyumluluk). Var olan kayıtlar bozulmasın diye `fromMap` bunu kullanır.
  static Set<int> repeatDaysFromLegacy(String? rule, DateTime date) {
    switch (rule) {
      case 'daily':
        return {1, 2, 3, 4, 5, 6, 7};
      case 'weekdays':
        return {1, 2, 3, 4, 5};
      case 'weekly':
        return {date.weekday};
      default:
        return {};
    }
  }

  TaskModel copyWith({
    String? title,
    String? note,
    DateTime? date,
    TaskPriority? priority,
    TaskCategory? category,
    bool? done,
    DateTime? reminderTime,
    Set<int>? repeatDays,
    List<SubTask>? subTasks,
    bool? isAllDay,
  }) {
    return TaskModel(
      id: id,
      title: title ?? this.title,
      note: note ?? this.note,
      date: date ?? this.date,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      done: done ?? this.done,
      reminderTime: reminderTime ?? this.reminderTime,
      repeatDays: repeatDays ?? this.repeatDays,
      subTasks: subTasks ?? this.subTasks,
      isAllDay: isAllDay ?? this.isAllDay,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'note': note,
        'date': date.toIso8601String(),
        'priority': priority.name,
        'category': category.name,
        'done': done,
        'reminderTime': reminderTime?.toIso8601String(),
        'repeatDays': repeatDays.toList(),
        'subTasks': subTasks.map((s) => s.toMap()).toList(),
        'isAllDay': isAllDay,
      };

  factory TaskModel.fromMap(Map map) {
    final date = DateTime.parse(map['date'] as String);
    final Set<int> repeatDays = map['repeatDays'] != null
        ? (map['repeatDays'] as List).map((e) => (e as num).toInt()).toSet()
        : repeatDaysFromLegacy(map['repeatRule'] as String?, date);
    return TaskModel(
      id: map['id'] as String,
      title: map['title'] as String,
      note: map['note'] as String?,
      date: date,
      priority: TaskPriority.values.byName(map['priority'] as String? ?? 'medium'),
      category: TaskCategory.values.byName(map['category'] as String? ?? 'personal'),
      done: map['done'] as bool? ?? false,
      reminderTime: map['reminderTime'] != null ? DateTime.parse(map['reminderTime'] as String) : null,
      repeatDays: repeatDays,
      subTasks: (map['subTasks'] as List? ?? []).map((e) => SubTask.fromMap(e as Map)).toList(),
      isAllDay: map['isAllDay'] as bool? ?? true,
    );
  }
}
