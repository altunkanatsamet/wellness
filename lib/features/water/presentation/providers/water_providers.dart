import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/water_repository.dart';
import '../../domain/water_entry.dart';

final waterRepositoryProvider = Provider((ref) => WaterRepository());

class WaterNotifier extends StateNotifier<List<WaterEntry>> {
  final WaterRepository repo;
  WaterNotifier(this.repo) : super(repo.getAll());

  void refresh() => state = repo.getAll();

  Future<void> addAmount(int ml) async {
    await repo.add(WaterEntry(id: const Uuid().v4(), dateTime: DateTime.now(), amountMl: ml));
    refresh();
  }

  Future<void> remove(String id) async {
    await repo.remove(id);
    refresh();
  }

  Future<void> setGoal(int ml) async {
    await repo.setGoal(ml);
    refresh();
  }
}

final waterProvider = StateNotifierProvider<WaterNotifier, List<WaterEntry>>((ref) => WaterNotifier(ref.watch(waterRepositoryProvider)));

final waterTodayTotalProvider = Provider((ref) {
  ref.watch(waterProvider);
  return ref.read(waterRepositoryProvider).totalForDay(DateTime.now());
});

final waterGoalProvider = Provider((ref) {
  ref.watch(waterProvider);
  return ref.read(waterRepositoryProvider).goalMl();
});
