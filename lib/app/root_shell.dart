import 'package:flutter/material.dart';
import '../core/theme/app_tokens.dart';
import '../shared/providers/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RootShell extends ConsumerWidget {
  final Widget child;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const RootShell({super.key, required this.child, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final items = [
      (Icons.home_rounded, Icons.home_outlined, s.home),
      (Icons.calendar_month_rounded, Icons.calendar_month_outlined, s.planner),
      (Icons.restaurant_rounded, Icons.restaurant_outlined, s.nutrition),
      (Icons.insights_rounded, Icons.insights_outlined, s.stats),
      (Icons.person_rounded, Icons.person_outline_rounded, s.profile),
    ];

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: AppShadows.elevated(Theme.of(context).brightness),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Row(
              children: List.generate(items.length, (i) {
                final selected = i == currentIndex;
                final (activeIcon, inactiveIcon, label) = items[i];
                return Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: AnimatedContainer(
                      duration: AppDurations.fast,
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selected ? activeIcon : inactiveIcon,
                            color: selected ? Theme.of(context).colorScheme.primary : context.colors.textTertiary,
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.clip,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected ? Theme.of(context).colorScheme.primary : context.colors.textTertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
