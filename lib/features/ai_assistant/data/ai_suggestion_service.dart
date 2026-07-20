import '../domain/ai_suggestion.dart';

/// Kural tabanlı öneri motoru. Kullanıcının gerçek günlük verilerinden
/// (kalori, makro, su, görev, alışkanlık) anlamlı, kişisel öneriler üretir.
///
/// NOT: Bu servis, ileride Anthropic API (Claude) çağrısıyla değiştirilebilecek
/// şekilde tasarlanmıştır — arayüzü aynı kalır, sadece `generate` içindeki mantık
/// bir LLM çağrısına dönüştürülebilir.
class AiSuggestionService {
  List<AiSuggestion> generate({
    required double caloriesEaten,
    required double calorieGoal,
    required double proteinEaten,
    required double proteinGoal,
    required double carbsEaten,
    required double carbGoal,
    required double fatEaten,
    required double fatGoal,
    required int waterMl,
    required int waterGoalMl,
    required int tasksTotal,
    required int tasksDone,
    required int longestHabitStreak,
  }) {
    final suggestions = <AiSuggestion>[];
    final hour = DateTime.now().hour;

    // Su
    final waterRatio = waterGoalMl == 0 ? 1 : waterMl / waterGoalMl;
    if (waterRatio < 0.5 && hour >= 14) {
      suggestions.add(AiSuggestion(
        icon: 'water_drop',
        title: 'Biraz su molası? 💧',
        message: 'Bugün hedefinin sadece %${(waterRatio * 100).round()}\'ini karşıladın. Birkaç bardak su içsen iyi olur.',
        type: AiSuggestionType.reminder,
      ));
    }

    // Protein
    final proteinRatio = proteinGoal == 0 ? 1 : proteinEaten / proteinGoal;
    if (proteinRatio < 0.6 && hour >= 15) {
      final missing = (proteinGoal - proteinEaten).clamp(0, proteinGoal).round();
      suggestions.add(AiSuggestion(
        icon: 'egg',
        title: 'Protein biraz eksik kalmış',
        message: 'Günlük hedefine ulaşman için yaklaşık ${missing}g daha proteine ihtiyacın var. Yumurta, tavuk göğsü veya yoğurt iyi gider.',
        type: AiSuggestionType.nutrition,
      ));
    }

    // Kalori aşımı
    if (calorieGoal > 0 && caloriesEaten > calorieGoal * 1.1) {
      suggestions.add(AiSuggestion(
        icon: 'local_fire_department',
        title: 'Bugün biraz üzerine çıktın',
        message: 'Hedefinin üzerinde kalori aldın, sorun değil — yarın hafif bir kahvaltıyla dengelemeyi düşünebilirsin.',
        type: AiSuggestionType.nutrition,
      ));
    }

    // Görevler
    if (tasksTotal > 0) {
      final ratio = tasksDone / tasksTotal;
      if (ratio == 1) {
        suggestions.add(AiSuggestion(
          icon: 'celebration',
          title: 'Günü tamamladın! 🎉',
          message: 'Bugünkü tüm görevlerini bitirdin. Güçlü bir gündü, bu tempoyu sürdür.',
          type: AiSuggestionType.motivation,
        ));
      } else if (ratio < 0.5 && hour >= 18) {
        suggestions.add(AiSuggestion(
          icon: 'task_alt',
          title: 'Görevlerin seni bekliyor',
          message: 'Bugün görevlerinin %${(ratio * 100).round()}\'ini tamamladın. Kalanlardan en kısasıyla başlasan hızlanırsın.',
          type: AiSuggestionType.task,
        ));
      }
    }

    // Alışkanlık serisi
    if (longestHabitStreak >= 7) {
      suggestions.add(AiSuggestion(
        icon: 'local_fire_department',
        title: 'Güçlü bir seri! 🔥 $longestHabitStreak gün',
        message: 'Alışkanlıklarında gerçekten istikrarlısın. Bu tempoyu korumaya devam et.',
        type: AiSuggestionType.motivation,
      ));
    }

    if (suggestions.isEmpty) {
      suggestions.add(AiSuggestion(
        icon: 'auto_awesome',
        title: 'İyi gidiyorsun ✨',
        message: 'Bugün her şey dengeli görünüyor. Su, beslenme ve görevlerini takip etmeye devam et.',
        type: AiSuggestionType.motivation,
      ));
    }

    return suggestions;
  }
}
