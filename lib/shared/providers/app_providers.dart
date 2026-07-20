import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'hive_boxes.dart';

/// Tema modu: sistem / açık / koyu. Ayarlar ekranından değiştirilir ve kalıcıdır.
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(_load());

  static Box get _box => Hive.box(HiveBoxes.settings);

  static ThemeMode _load() {
    final raw = _box.get('themeMode', defaultValue: 'system') as String;
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  void set(ThemeMode mode) {
    state = mode;
    _box.put('themeMode', mode.name);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) => ThemeModeNotifier());

/// Uygulama dili: tr / en. Basit string tablosu ile yönetilir (bkz. AppStrings).
class LocaleNotifier extends StateNotifier<String> {
  LocaleNotifier() : super(_load());

  static Box get _box => Hive.box(HiveBoxes.settings);

  static String _load() => _box.get('locale', defaultValue: 'tr') as String;

  void set(String code) {
    state = code;
    _box.put('locale', code);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, String>((ref) => LocaleNotifier());
