import 'package:hive_flutter/hive_flutter.dart';
import '../../../shared/providers/hive_boxes.dart';
import '../../../core/utils/date_utils.dart';
import '../domain/water_entry.dart';

class WaterRepository {
  Box get _box => Hive.box(HiveBoxes.water);

  List<WaterEntry> getAll() => _box.values.map((e) => WaterEntry.fromMap(e as Map)).toList();

  List<WaterEntry> getForDay(DateTime day) =>
      getAll().where((w) => AppDateUtils.isSameDay(w.dateTime, day)).toList();

  int totalForDay(DateTime day) => getForDay(day).fold(0, (sum, e) => sum + e.amountMl);

  Future<void> add(WaterEntry entry) => _box.put(entry.id, entry.toMap());

  Future<void> remove(String id) => _box.delete(id);

  int goalMl() {
    final settingsBox = Hive.box(HiveBoxes.settings);
    return settingsBox.get('waterGoalMl', defaultValue: 2500) as int;
  }

  Future<void> setGoal(int ml) async {
    final settingsBox = Hive.box(HiveBoxes.settings);
    await settingsBox.put('waterGoalMl', ml);
  }
}
