import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/organic_pattern.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/providers/app_strings.dart';
// AppStrings type used directly below
import '../../planner/presentation/providers/task_providers.dart';
import '../../nutrition/presentation/providers/nutrition_providers.dart';
import '../../water/presentation/providers/water_providers.dart';
import '../../habits/presentation/providers/habit_providers.dart';
import '../../weight/presentation/providers/weight_providers.dart';
import '../../ai_assistant/presentation/providers/ai_providers.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import 'widgets/calorie_hero_card.dart';
import 'widgets/water_quick_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting(AppStrings s) {
    final h = DateTime.now().hour;
    if (h < 12) return s.goodMorning;
    if (h < 18) return s.goodAfternoon;
    return s.goodEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final name = ref.watch(profileNameProvider);
    final today = DateTime.now();
    final tasks = ref.watch(todayTasksProvider);
    final totals = ref.watch(todayTotalsProvider);
    final nutritionRepo = ref.watch(nutritionRepositoryProvider);
    final habits = ref.watch(habitListProvider);
    final habitRepo = ref.watch(habitRepositoryProvider);
    final latestWeight = ref.watch(latestWeightProvider);
    final suggestions = ref.watch(aiSuggestionsProvider);

    final calorieRatio = nutritionRepo.calorieGoal == 0 ? 0.0 : (totals.calories / nutritionRepo.calorieGoal).clamp(0, 1.2);

    final sections = <Widget>[
      // Karşılama
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_greeting(s), style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 2),
                Text(name, style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 4),
                Text(AppDateUtils.formatFullTr(today), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.push('/settings'),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.xxxl),

      // Kalori bütçesi (büyük hero kart)
      CalorieHeroCard(
        eaten: totals.calories,
        burned: 0,
        goal: nutritionRepo.calorieGoal,
        onTap: () => context.push('/nutrition'),
      ),

      const SizedBox(height: AppSpacing.lg),

      // Su bandı
      const WaterQuickCard(),

      const SizedBox(height: AppSpacing.xxxl),

      // AI önerisi
      if (suggestions.isNotEmpty) ...[
        SectionHeader(title: s.aiAssistant, actionLabel: null, onAction: () => context.push('/ai-assistant')),
        GestureDetector(
          onTap: () => context.push('/ai-assistant'),
          child: AppCard(
            gradient: const LinearGradient(colors: AppColors.heroGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                OrganicPattern(color: Colors.white, borderRadius: AppRadius.lgR),
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 28),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            suggestions.first.title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            suggestions.first.message,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxxl),
      ],

      // Bugünkü görevler
      SectionHeader(title: s.todayTasks, actionLabel: s.addTask, onAction: () => context.push('/planner')),
      if (tasks.isEmpty)
        const AppCard(child: EmptyState(icon: Icons.event_available_rounded, title: 'Bugün için görev yok'))
      else
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            children: tasks.take(4).map((t) {
              return ListTile(
                onTap: () => ref.read(taskListProvider.notifier).toggle(t.id),
                contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                leading: AnimatedContainer(
                  duration: AppDurations.fast,
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.done ? AppColors.success : Colors.transparent,
                    border: Border.all(color: t.done ? AppColors.success : context.colors.border, width: 2),
                  ),
                  child: t.done ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
                ),
                title: Text(
                  t.title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        decoration: t.done ? TextDecoration.lineThrough : null,
                        color: t.done ? context.colors.textTertiary : null,
                      ),
                ),
              );
            }).toList(),
          ),
        ),

      const SizedBox(height: AppSpacing.xxxl),

      // Alışkanlıklar
      SectionHeader(title: s.habits, actionLabel: s.newHabit, onAction: () => context.push('/habits')),
      if (habits.isEmpty)
        const AppCard(child: EmptyState(icon: Icons.emoji_events_outlined, title: 'Henüz alışkanlık eklenmedi'))
      else
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: habits.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, i) {
              final h = habits[i];
              final done = habitRepo.isDoneOn(h.id, today);
              final streak = habitRepo.currentStreak(h.id);
              return GestureDetector(
                onTap: () => ref.read(habitListProvider.notifier).toggleToday(h.id),
                child: AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  color: done ? AppColors.success.withValues(alpha: 0.12) : null,
                  child: SizedBox(
                    width: 96,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(done ? Icons.check_circle_rounded : Icons.circle_outlined, color: done ? AppColors.success : context.colors.textTertiary),
                        const SizedBox(height: AppSpacing.xs),
                        Text(h.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelMedium),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.local_fire_department_rounded, size: 14, color: context.colors.textTertiary),
                            const SizedBox(width: 2),
                            Text('$streak', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

      const SizedBox(height: AppSpacing.xxxl),

      // Kilo + Haftalık ilerleme
      Row(
        children: [
          Expanded(
            child: AppCard(
              onTap: () => context.push('/weight'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [const Icon(Icons.monitor_weight_outlined, size: 18), const SizedBox(width: AppSpacing.xs), Text(s.weight, style: Theme.of(context).textTheme.labelMedium)]),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    latestWeight != null ? '${latestWeight.weightKg.toStringAsFixed(1)} kg' : '—',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: AppCard(
              onTap: () => context.push('/stats'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [const Icon(Icons.trending_up_rounded, size: 18), const SizedBox(width: AppSpacing.xs), Text(s.weeklyProgress, style: Theme.of(context).textTheme.labelMedium)]),
                  const SizedBox(height: AppSpacing.sm),
                  Text('${(calorieRatio * 100).clamp(0, 100).round()}%', style: Theme.of(context).textTheme.headlineSmall),
                ],
              ),
            ),
          ),
        ],
      ),

      const SizedBox(height: AppSpacing.xxxl),

      // Hızlı işlemler
      SectionHeader(title: s.quickActions),
      Row(
        children: [
          _QuickAction(icon: Icons.add_task_rounded, label: s.addTask, onTap: () => context.push('/planner')),
          const SizedBox(width: AppSpacing.md),
          _QuickAction(icon: Icons.restaurant_menu_rounded, label: s.addMeal, onTap: () => context.push('/nutrition')),
          const SizedBox(width: AppSpacing.md),
          _QuickAction(icon: Icons.water_drop_rounded, label: s.addWater, onTap: () => ref.read(waterProvider.notifier).addAmount(250)),
        ],
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.huge),
              sliver: AnimationLimiter(
                child: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 420),
                      child: SlideAnimation(
                        verticalOffset: 32,
                        child: FadeInAnimation(child: sections[index]),
                      ),
                    ),
                    childCount: sections.length,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: AppSpacing.sm),
            Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}
