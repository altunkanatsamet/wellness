import 'package:hive_flutter/hive_flutter.dart';
import '../../../shared/providers/hive_boxes.dart';

class ProfileRepository {
  Box get _box => Hive.box(HiveBoxes.profile);

  String get name => _box.get('name', defaultValue: 'Misafir Kullanıcı') as String;
  Future<void> setName(String name) => _box.put('name', name);

  double get heightCm => (_box.get('heightCm', defaultValue: 170) as num).toDouble();
  Future<void> setHeight(double cm) => _box.put('heightCm', cm);

  String? get photoPath => _box.get('photoPath') as String?;
  Future<void> setPhotoPath(String path) => _box.put('photoPath', path);
}
