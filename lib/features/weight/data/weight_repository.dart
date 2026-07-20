import 'package:hive_flutter/hive_flutter.dart';
import '../../../shared/providers/hive_boxes.dart';
import '../domain/weight_entry.dart';

class WeightRepository {
  Box get _box => Hive.box(HiveBoxes.weightEntries);

  List<WeightEntry> getAll() {
    final list = _box.values.map((e) => WeightEntry.fromMap(e as Map)).toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  Future<void> add(WeightEntry entry) => _box.put(entry.id, entry.toMap());
  Future<void> remove(String id) => _box.delete(id);

  WeightEntry? get latest => getAll().isEmpty ? null : getAll().last;

  double bmi(double heightCm) {
    final latestEntry = latest;
    if (latestEntry == null) return 0;
    final h = heightCm / 100;
    return latestEntry.weightKg / (h * h);
  }
}
