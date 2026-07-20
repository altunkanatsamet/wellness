/// Sohbet yanıtlarını üretmek için kullanıcının o anki verilerinin anlık görüntüsü.
class AiUserContext {
  final double caloriesEaten;
  final double calorieGoal;
  final double proteinEaten;
  final double proteinGoal;
  final int waterMl;
  final int waterGoalMl;
  final int tasksTotal;
  final int tasksDone;
  final double? latestWeightKg;
  final double? bmi;
  final int activeHabitsCount;
  final int longestHabitStreak;

  const AiUserContext({
    required this.caloriesEaten,
    required this.calorieGoal,
    required this.proteinEaten,
    required this.proteinGoal,
    required this.waterMl,
    required this.waterGoalMl,
    required this.tasksTotal,
    required this.tasksDone,
    this.latestWeightKg,
    this.bmi,
    required this.activeHabitsCount,
    required this.longestHabitStreak,
  });
}

/// Kural tabanlı sohbet motoru: kullanıcının mesajındaki anahtar kelimelere göre
/// gerçek günlük verilerinden yanıt üretir.
///
/// NOT: Bu servis, ileride Anthropic API (Claude) çağrısıyla değiştirilebilecek
/// şekilde tasarlanmıştır — arayüzü aynı kalır, sadece `reply` içindeki mantık
/// bir LLM çağrısına dönüştürülebilir.
class AiChatService {
  String reply(String message, AiUserContext ctx) {
    final m = message.trim().toLowerCase();

    if (m.isEmpty) return 'Bir şeyler yazarsan sana yardımcı olabilirim.';

    if (_containsAny(m, ['merhaba', 'selam', 'günaydın', 'iyi günler', 'iyi akşamlar'])) {
      return 'Merhaba! Kalori, su, protein, görev, kilo veya alışkanlıklarınla ilgili soru sorabilirsin.';
    }

    if (_containsAny(m, ['teşekkür', 'sağol', 'sağ ol'])) {
      return 'Rica ederim, başka bir konuda yardımcı olmamı ister misin?';
    }

    if (_containsAny(m, ['yardım', 'ne yapabilirsin', 'neler yapabilirsin'])) {
      return 'Bugünkü kalori, protein, su, görev, kilo ve alışkanlık durumun hakkında soru sorabilirsin. '
          'Örneğin: "bugün kaç kalori aldım", "su hedefime ne kadar kaldı", "görevlerim ne durumda".';
    }

    if (_containsAny(m, ['kalori'])) {
      final remaining = ctx.calorieGoal - ctx.caloriesEaten;
      if (ctx.calorieGoal == 0) return 'Henüz bir kalori hedefi belirlemedin. Ayarlar\'dan hedefini girebilirsin.';
      if (remaining >= 0) {
        return 'Bugün ${ctx.caloriesEaten.round()} kcal aldın, hedefine ${remaining.round()} kcal kaldı.';
      }
      return 'Bugün kalori hedefini ${remaining.abs().round()} kcal aştın. Yarın dengelemeyi düşünebilirsin.';
    }

    if (_containsAny(m, ['protein'])) {
      if (ctx.proteinGoal == 0) return 'Henüz bir protein hedefi belirlemedin.';
      final remaining = (ctx.proteinGoal - ctx.proteinEaten).clamp(0, ctx.proteinGoal);
      if (remaining <= 0) return 'Bugünkü protein hedefine zaten ulaştın, harika gidiyor! 💪';
      return 'Bugün ${ctx.proteinEaten.round()}g protein aldın, hedefine ${remaining.round()}g kaldı.';
    }

    if (_containsAny(m, ['su', 'water'])) {
      if (ctx.waterGoalMl == 0) return 'Henüz bir su hedefi belirlemedin.';
      final percent = (ctx.waterMl / ctx.waterGoalMl * 100).round();
      if (ctx.waterMl >= ctx.waterGoalMl) return 'Bugünkü su hedefine ulaştın: ${ctx.waterMl}ml. Aferin! 💧';
      return 'Bugün ${ctx.waterMl}ml su içtin, günlük hedefinin %$percent\'ini karşıladın.';
    }

    if (_containsAny(m, ['görev', 'task'])) {
      if (ctx.tasksTotal == 0) return 'Bugün için planlanmış bir görevin yok, keyfine bak.';
      if (ctx.tasksDone == ctx.tasksTotal) return 'Bugünkü ${ctx.tasksTotal} görevin hepsini bitirdin, güçlü bir gündü! 🎉';
      return 'Bugünkü ${ctx.tasksTotal} görevden ${ctx.tasksDone} tanesini tamamladın.';
    }

    if (_containsAny(m, ['kilo', 'ağırlık', 'bmi', 'vücut kitle'])) {
      if (ctx.latestWeightKg == null) return 'Henüz bir kilo kaydın yok. Kilo sekmesinden ilk kaydını ekleyebilirsin.';
      final bmiText = ctx.bmi != null ? ', BMI: ${ctx.bmi!.toStringAsFixed(1)}' : '';
      return 'Son kaydettiğin kilo: ${ctx.latestWeightKg!.toStringAsFixed(1)} kg$bmiText.';
    }

    if (_containsAny(m, ['alışkanlık', 'streak', 'seri'])) {
      if (ctx.activeHabitsCount == 0) return 'Henüz bir alışkanlık eklemedin. Alışkanlıklar sekmesinden başlayabilirsin.';
      return '${ctx.activeHabitsCount} aktif alışkanlığın var, en uzun serin ${ctx.longestHabitStreak} gün.';
    }

    return 'Bunu tam olarak anlayamadım. Kalori, su, protein, görev, kilo veya alışkanlıklarınla ilgili bir soru sorabilirsin.';
  }

  bool _containsAny(String text, List<String> keywords) => keywords.any(text.contains);
}
