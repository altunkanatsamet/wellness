import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/organic_pattern.dart';
import '../../../shared/providers/app_strings.dart';
import 'providers/ai_providers.dart';
import 'widgets/ai_chat_view.dart';
import '../domain/ai_suggestion.dart';

enum _AiView { suggestions, chat }

class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  _AiView _view = _AiView.suggestions;

  IconData _iconFor(String name) => switch (name) {
        'water_drop' => Icons.water_drop_rounded,
        'egg' => Icons.egg_alt_rounded,
        'local_fire_department' => Icons.local_fire_department_rounded,
        'celebration' => Icons.celebration_rounded,
        'task_alt' => Icons.task_alt_rounded,
        _ => Icons.auto_awesome_rounded,
      };

  Color _colorFor(AiSuggestionType type) => switch (type) {
        AiSuggestionType.nutrition => AppColors.tertiary,
        AiSuggestionType.task => AppColors.primary,
        AiSuggestionType.reminder => AppColors.secondary,
        AiSuggestionType.motivation => AppColors.success,
        AiSuggestionType.weight => AppColors.info,
      };

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s.aiAssistant)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.md),
            child: AppSegmentedControl<_AiView>(
              value: _view,
              options: _AiView.values,
              labelBuilder: (v) => v == _AiView.suggestions ? 'Öneriler' : 'Sohbet',
              onChanged: (v) => setState(() => _view = v),
            ),
          ),
          Expanded(child: _view == _AiView.suggestions ? _buildSuggestions(context) : const AiChatView()),
        ],
      ),
    );
  }

  Widget _buildSuggestions(BuildContext context) {
    final suggestions = ref.watch(aiSuggestionsProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.huge),
      children: [
        AppCard(
          gradient: const LinearGradient(colors: AppColors.heroGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              OrganicPattern(color: Colors.white, borderRadius: AppRadius.lgR),
              Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 32),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Verilerine göre bugün için ${suggestions.length} önerim var',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        AnimationLimiter(
          child: Column(
            children: suggestions.asMap().entries.map((entry) {
              final sug = entry.value;
              return AnimationConfiguration.staggeredList(
                position: entry.key,
                duration: const Duration(milliseconds: 380),
                child: SlideAnimation(
                  verticalOffset: 24,
                  child: FadeInAnimation(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: AppCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(color: _colorFor(sug.type).withValues(alpha: 0.12), borderRadius: AppRadius.mdR),
                              child: Icon(_iconFor(sug.icon), color: _colorFor(sug.type), size: 20),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(sug.title, style: Theme.of(context).textTheme.titleMedium),
                                  const SizedBox(height: 4),
                                  Text(sug.message, style: Theme.of(context).textTheme.bodyMedium),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
