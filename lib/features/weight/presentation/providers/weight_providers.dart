import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/weight_repository.dart';
import '../../domain/weight_entry.dart';

final weightRepositoryProvider = Provider((ref) => WeightRepository());

class WeightNotifier extends StateNotifier<List<WeightEntry>> {
  final WeightRepository repo;
  WeightNotifier(this.repo) : super(repo.getAll());

  void refresh() => state = repo.getAll();

  Future<void> add({required double weightKg, double? waistCm, double? muscleRatePercent, double? fatRatePercent}) async {
    await repo.add(WeightEntry(
      id: const Uuid().v4(),
      date: DateTime.now(),
      weightKg: weightKg,
      waistCm: waistCm,
      muscleRatePercent: muscleRatePercent,
      fatRatePercent: fatRatePercent,
    ));
    refresh();
  }

  Future<void> remove(String id) async {
    await repo.remove(id);
    refresh();
  }
}

final weightListProvider = StateNotifierProvider<WeightNotifier, List<WeightEntry>>((ref) => WeightNotifier(ref.watch(weightRepositoryProvider)));

final latestWeightProvider = Provider((ref) {
  final list = ref.watch(weightListProvider);
  return list.isEmpty ? null : list.last;
});
