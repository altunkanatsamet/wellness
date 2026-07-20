import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/task_repository.dart';
import '../../domain/task_model.dart';
import '../../../../core/utils/date_utils.dart';

final taskRepositoryProvider = Provider((ref) => TaskRepository());

class TaskListNotifier extends StateNotifier<List<TaskModel>> {
  final TaskRepository repo;
  TaskListNotifier(this.repo) : super(repo.getAll());

  void refresh() => state = repo.getAll();

  Future<void> add(TaskModel task) async {
    await repo.upsert(task);
    refresh();
  }

  Future<void> update(TaskModel task) async {
    await repo.upsert(task);
    refresh();
  }

  Future<void> remove(String id) async {
    await repo.delete(id);
    refresh();
  }

  Future<void> toggle(String id) async {
    await repo.toggleDone(id);
    refresh();
  }
}

final taskListProvider = StateNotifierProvider<TaskListNotifier, List<TaskModel>>((ref) {
  return TaskListNotifier(ref.watch(taskRepositoryProvider));
});

/// Belirli bir gün için görevler (tekrarlayan görevleri de hesaba katar).
final tasksForDayProvider = Provider.family<List<TaskModel>, DateTime>((ref, day) {
  final all = ref.watch(taskListProvider);
  return all.where((t) {
    if (AppDateUtils.isSameDay(t.date, day)) return true;
    if (t.repeatRule == 'daily' && t.date.isBefore(day)) return true;
    if (t.repeatRule == 'weekdays' && t.date.isBefore(day) && day.weekday <= 5) return true;
    if (t.repeatRule == 'weekly' && t.date.isBefore(day) && t.date.weekday == day.weekday) return true;
    return false;
  }).toList()
    ..sort((a, b) => a.priority.index.compareTo(b.priority.index));
});

final todayTasksProvider = Provider((ref) => ref.watch(tasksForDayProvider(DateTime.now())));

const uuid = Uuid();
