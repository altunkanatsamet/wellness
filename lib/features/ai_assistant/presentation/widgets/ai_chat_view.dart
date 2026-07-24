import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/chat_message.dart';
import '../providers/ai_chat_providers.dart';
import '../../../planner/domain/task_model.dart';
import '../../../planner/presentation/providers/task_providers.dart';

/// AI koçla sohbet görünümü: mesaj balonları, yapılandırılmış plan kartları
/// (spor programı / diyet planı + "Planlayıcıma ekle"), hızlı öneri çipleri
/// ve alt giriş alanı. Yanıtlar Gemini'den (Worker proxy üzerinden) gelir;
/// ulaşılamazsa kural tabanlı motor devreye girer.
class AiChatView extends ConsumerStatefulWidget {
  const AiChatView({super.key});

  @override
  ConsumerState<AiChatView> createState() => _AiChatViewState();
}

class _AiChatViewState extends ConsumerState<AiChatView> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  static const _quickPrompts = [
    ('🏋️ Spor programı', 'Bana bugünkü durumuma ve hedeflerime uygun haftalık bir spor programı hazırlar mısın?'),
    ('🥗 Diyet planı', 'Kalori ve protein hedeflerime göre 3 günlük bir diyet planı oluşturur musun?'),
    ('🔥 Motivasyon', 'Bugünkü verilerime bakıp bana kısa bir motivasyon konuşması yapar mısın?'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: AppDurations.base,
        curve: Curves.easeOut,
      );
    });
  }

  void _send([String? preset]) {
    final text = preset ?? _controller.text;
    if (text.trim().isEmpty) return;
    if (preset == null) _controller.clear();
    ref.read(chatMessagesProvider.notifier).send(text).then((_) => _scrollToBottom());
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatMessagesProvider);
    final isTyping = ref.watch(chatTypingProvider);
    _scrollToBottom();

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.lg),
            itemCount: messages.length + (isTyping ? 1 : 0),
            itemBuilder: (context, i) {
              if (i >= messages.length) return const _TypingBubble();
              return _MessageBubble(message: messages[i]);
            },
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            itemCount: _quickPrompts.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, i) {
              final (label, prompt) = _quickPrompts[i];
              return ActionChip(
                label: Text(label),
                onPressed: isTyping ? null : () => _send(prompt),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Koçuna bir şey sor…',
                      filled: true,
                      fillColor: context.colors.surfaceAlt,
                      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                      border: OutlineInputBorder(borderRadius: AppRadius.pillR, borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Material(
                  color: AppColors.primary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: _send,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(width: 44, height: 44, child: Icon(Icons.arrow_upward_rounded, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MessageBubble extends ConsumerWidget {
  final ChatMessage message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUser = message.sender == ChatSender.user;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isUser) ...[
                const _AssistantAvatar(),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isUser ? AppColors.primary : context.colors.surfaceAlt,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(AppRadius.md),
                      topRight: const Radius.circular(AppRadius.md),
                      bottomLeft: Radius.circular(isUser ? AppRadius.md : 4),
                      bottomRight: Radius.circular(isUser ? 4 : AppRadius.md),
                    ),
                  ),
                  child: Text(
                    message.text,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: isUser ? Colors.white : null),
                  ),
                ),
              ),
            ],
          ),
          if (message.plan != null)
            Padding(
              padding: const EdgeInsets.only(left: 36, top: AppSpacing.sm),
              child: _PlanCard(plan: message.plan!),
            ),
        ],
      ),
    );
  }
}

/// Gemini'nin ürettiği spor/diyet planını gösteren koyu yeşil kart.
/// "Planlayıcıma ekle" ile plan öğeleri gerçek TaskModel kayıtlarına dönüşür.
class _PlanCard extends ConsumerStatefulWidget {
  final ChatPlan plan;
  const _PlanCard({required this.plan});

  @override
  ConsumerState<_PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends ConsumerState<_PlanCard> {
  bool _added = false;

  Future<void> _addToPlanner() async {
    final today = DateTime.now();
    final notifier = ref.read(taskListProvider.notifier);
    var count = 0;
    for (final day in widget.plan.days) {
      final date = DateTime(today.year, today.month, today.day).add(Duration(days: day.day - 1));
      for (final item in day.items) {
        final match = item.time == null ? null : RegExp(r'^(\d{1,2})[:.](\d{2})').firstMatch(item.time!);
        final hasTime = match != null;
        final taskDate = hasTime
            ? DateTime(date.year, date.month, date.day, int.parse(match.group(1)!), int.parse(match.group(2)!))
            : date;
        final noteParts = [
          widget.plan.title,
          if (item.kcal != null) '~${item.kcal} kcal',
          if (item.note != null && item.note!.isNotEmpty) item.note!,
        ];
        await notifier.add(TaskModel(
          id: uuid.v4(),
          title: item.name,
          note: noteParts.join(' · '),
          date: taskDate,
          isAllDay: !hasTime,
          category: TaskCategory.health,
        ));
        count++;
      }
    }
    if (!mounted) return;
    setState(() => _added = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$count öğe planlayıcına eklendi 🎯')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: AppColors.secondary, borderRadius: AppRadius.mdR),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), shape: BoxShape.circle),
                child: Icon(
                  plan.isWorkout ? Icons.fitness_center_rounded : Icons.restaurant_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  plan.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final day in plan.days) ...[
            Text(
              day.title == null || day.title!.isEmpty ? 'Gün ${day.day}' : 'Gün ${day.day} · ${day.title}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: const Color(0xFF9DC2FF)),
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final item in day.items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.time != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: AppRadius.pillR,
                        ),
                        child: Text(item.time!, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white)),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Expanded(
                      child: Text(
                        item.note == null || item.note!.isEmpty ? item.name : '${item.name} — ${item.note}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.92)),
                      ),
                    ),
                    if (item.kcal != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Text('${item.kcal} kcal',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.tertiary)),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: _added
                ? Text('Planlayıcıya eklendi ✓',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(color: const Color(0xFF9DC2FF)))
                : FilledButton.icon(
                    onPressed: _addToPlanner,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                      shape: RoundedRectangleBorder(borderRadius: AppRadius.pillR),
                    ),
                    icon: const Icon(Icons.event_available_rounded, size: 18),
                    label: const Text('Planlayıcıma ekle'),
                  ),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const _AssistantAvatar(),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            decoration: BoxDecoration(
              color: context.colors.surfaceAlt,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.md),
                topRight: Radius.circular(AppRadius.md),
                bottomRight: Radius.circular(AppRadius.md),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: Text('yazıyor…', style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _AssistantAvatar extends StatelessWidget {
  const _AssistantAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(color: context.colors.iconBg, shape: BoxShape.circle),
      child: const Icon(Icons.auto_awesome_rounded, size: 14, color: AppColors.secondary),
    );
  }
}
