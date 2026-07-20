import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/habit_repository.dart';
import '../../domain/habit_model.dart';

final habitRepositoryProvider = Provider((ref) => HabitRepository());

class HabitListNotifier extends StateNotifier<List<HabitModel>> {
  final HabitRepository repo;
  HabitListNotifier(this.repo) : super(repo.getAll());

  void refresh() => state = repo.getAll();

  Future<void> add(String title, {String icon = 'check', int targetPerWeek = 7}) async {
    await repo.add(HabitModel(id: const Uuid().v4(), title: title, icon: icon, targetPerWeek: targetPerWeek, createdAt: DateTime.now()));
    refresh();
  }

  Future<void> remove(String id) async {
    await repo.delete(id);
    refresh();
  }

  Future<void> toggleToday(String id) async {
    await repo.toggleDay(id, DateTime.now());
    refresh();
  }
}

final habitListProvider = StateNotifierProvider<HabitListNotifier, List<HabitModel>>((ref) => HabitListNotifier(ref.watch(habitRepositoryProvider)));
