import 'package:hive_flutter/hive_flutter.dart';
import '../../../shared/providers/hive_boxes.dart';
import '../domain/task_model.dart';

class TaskRepository {
  Box get _box => Hive.box(HiveBoxes.tasks);

  List<TaskModel> getAll() {
    return _box.values.map((e) => TaskModel.fromMap(e as Map)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<void> upsert(TaskModel task) => _box.put(task.id, task.toMap());

  Future<void> delete(String id) => _box.delete(id);

  Future<void> toggleDone(String id) async {
    final raw = _box.get(id);
    if (raw == null) return;
    final task = TaskModel.fromMap(raw as Map);
    await upsert(task.copyWith(done: !task.done));
  }
}
