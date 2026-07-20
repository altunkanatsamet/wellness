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
  final String? repeatRule; // null, 'daily', 'weekly', 'weekdays'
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
    this.repeatRule,
    this.subTasks = const [],
    this.isAllDay = true,
  });

  TaskModel copyWith({
    String? title,
    String? note,
    DateTime? date,
    TaskPriority? priority,
    TaskCategory? category,
    bool? done,
    DateTime? reminderTime,
    String? repeatRule,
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
      repeatRule: repeatRule ?? this.repeatRule,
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
        'repeatRule': repeatRule,
        'subTasks': subTasks.map((s) => s.toMap()).toList(),
        'isAllDay': isAllDay,
      };

  factory TaskModel.fromMap(Map map) => TaskModel(
        id: map['id'] as String,
        title: map['title'] as String,
        note: map['note'] as String?,
        date: DateTime.parse(map['date'] as String),
        priority: TaskPriority.values.byName(map['priority'] as String? ?? 'medium'),
        category: TaskCategory.values.byName(map['category'] as String? ?? 'personal'),
        done: map['done'] as bool? ?? false,
        reminderTime: map['reminderTime'] != null ? DateTime.parse(map['reminderTime'] as String) : null,
        repeatRule: map['repeatRule'] as String?,
        subTasks: (map['subTasks'] as List? ?? []).map((e) => SubTask.fromMap(e as Map)).toList(),
        isAllDay: map['isAllDay'] as bool? ?? true,
      );
}
