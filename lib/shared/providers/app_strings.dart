import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_providers.dart';

/// Basit, bağımlılıksız çeviri sistemi. flutter gen-l10n gerektirmez.
/// Kullanım: `ref.watch(stringsProvider).home`
class AppStrings {
  final String locale;
  AppStrings(this.locale);

  bool get _en => locale == 'en';

  String get appName => 'Vitalis';
  String get home => _en ? 'Home' : 'Ana Sayfa';
  String get planner => _en ? 'Planner' : 'Planlayıcı';
  String get nutrition => _en ? 'Nutrition' : 'Beslenme';
  String get stats => _en ? 'Stats' : 'İstatistik';
  String get profile => _en ? 'Profile' : 'Profil';
  String get water => _en ? 'Water' : 'Su';
  String get habits => _en ? 'Habits' : 'Alışkanlıklar';
  String get weight => _en ? 'Weight' : 'Kilo';
  String get aiAssistant => _en ? 'AI Assistant' : 'AI Asistan';
  String get settings => _en ? 'Settings' : 'Ayarlar';
  String get goodMorning => _en ? 'Good morning' : 'Günaydın';
  String get goodAfternoon => _en ? 'Good afternoon' : 'İyi günler';
  String get goodEvening => _en ? 'Good evening' : 'İyi akşamlar';
  String get todayTasks => _en ? "Today's tasks" : 'Bugünkü Görevler';
  String get weeklyProgress => _en ? 'Weekly Progress' : 'Haftalık İlerleme';
  String get quickActions => _en ? 'Quick Actions' : 'Hızlı İşlemler';
  String get addTask => _en ? 'Add task' : 'Görev ekle';
  String get addMeal => _en ? 'Add meal' : 'Öğün ekle';
  String get addWater => _en ? 'Add water' : 'Su ekle';
  String get logWeight => _en ? 'Log weight' : 'Kilo kaydet';
  String get calories => _en ? 'Calories' : 'Kalori';
  String get protein => _en ? 'Protein' : 'Protein';
  String get carbs => _en ? 'Carbs' : 'Karbonhidrat';
  String get fat => _en ? 'Fat' : 'Yağ';
  String get fiber => _en ? 'Fiber' : 'Lif';
  String get goal => _en ? 'Goal' : 'Hedef';
  String get streak => _en ? 'Streak' : 'Seri';
  String get save => _en ? 'Save' : 'Kaydet';
  String get cancel => _en ? 'Cancel' : 'Vazgeç';
  String get delete => _en ? 'Delete' : 'Sil';
  String get search => _en ? 'Search' : 'Ara';
  String get favorites => _en ? 'Favorites' : 'Favoriler';
  String get recent => _en ? 'Recent' : 'Son Aramalar';
  String get breakfast => _en ? 'Breakfast' : 'Kahvaltı';
  String get lunch => _en ? 'Lunch' : 'Öğle';
  String get dinner => _en ? 'Dinner' : 'Akşam';
  String get snack => _en ? 'Snack' : 'Ara Öğün';
  String get newHabit => _en ? 'New habit' : 'Yeni Alışkanlık';
  String get theme => _en ? 'Theme' : 'Tema';
  String get language => _en ? 'Language' : 'Dil';
  String get notifications => _en ? 'Notifications' : 'Bildirimler';
  String get backup => _en ? 'Backup' : 'Yedekleme';
  String get about => _en ? 'About' : 'Hakkında';
  String get premium => 'Premium';
}

final stringsProvider = Provider<AppStrings>((ref) {
  final locale = ref.watch(localeProvider);
  return AppStrings(locale);
});
