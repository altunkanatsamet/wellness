import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'root_shell.dart';
import '../shared/providers/hive_boxes.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/premium/presentation/premium_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/planner/presentation/planner_screen.dart';
import '../features/nutrition/presentation/nutrition_screen.dart';
import '../features/stats/presentation/stats_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/water/presentation/water_screen.dart';
import '../features/habits/presentation/habits_screen.dart';
import '../features/weight/presentation/weight_screen.dart';
import '../features/ai_assistant/presentation/ai_assistant_screen.dart';
import '../features/settings/presentation/settings_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Sayfa geçişlerinde fade+slide animasyonu.
CustomTransitionPage<T> _fadeSlidePage<T>(Widget child, GoRouterState state) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      final slide = Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(fade);
      return FadeTransition(opacity: fade, child: SlideTransition(position: slide, child: child));
    },
  );
}

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/login',
  // Misafir olarak devam edildiyse giriş ekranını atla.
  redirect: (context, state) {
    final continued = Hive.box(HiveBoxes.settings).get('guestContinued', defaultValue: false) as bool;
    if (state.matchedLocation == '/login' && continued) return '/home';
    return null;
  },
  routes: [
    GoRoute(parentNavigatorKey: _rootNavigatorKey, path: '/login', pageBuilder: (c, s) => _fadeSlidePage(const LoginScreen(), s)),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => RootShell(
        currentIndex: shell.currentIndex,
        onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        child: shell,
      ),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/home', pageBuilder: (c, s) => _fadeSlidePage(const HomeScreen(), s))]),
        StatefulShellBranch(routes: [GoRoute(path: '/planner', pageBuilder: (c, s) => _fadeSlidePage(const PlannerScreen(), s))]),
        StatefulShellBranch(routes: [GoRoute(path: '/nutrition', pageBuilder: (c, s) => _fadeSlidePage(const NutritionScreen(), s))]),
        StatefulShellBranch(routes: [GoRoute(path: '/stats', pageBuilder: (c, s) => _fadeSlidePage(const StatsScreen(), s))]),
        StatefulShellBranch(routes: [GoRoute(path: '/profile', pageBuilder: (c, s) => _fadeSlidePage(const ProfileScreen(), s))]),
      ],
    ),
    GoRoute(parentNavigatorKey: _rootNavigatorKey, path: '/water', pageBuilder: (c, s) => _fadeSlidePage(const WaterScreen(), s)),
    GoRoute(parentNavigatorKey: _rootNavigatorKey, path: '/habits', pageBuilder: (c, s) => _fadeSlidePage(const HabitsScreen(), s)),
    GoRoute(parentNavigatorKey: _rootNavigatorKey, path: '/weight', pageBuilder: (c, s) => _fadeSlidePage(const WeightScreen(), s)),
    GoRoute(parentNavigatorKey: _rootNavigatorKey, path: '/ai-assistant', pageBuilder: (c, s) => _fadeSlidePage(const AiAssistantScreen(), s)),
    GoRoute(parentNavigatorKey: _rootNavigatorKey, path: '/settings', pageBuilder: (c, s) => _fadeSlidePage(const SettingsScreen(), s)),
    GoRoute(parentNavigatorKey: _rootNavigatorKey, path: '/premium', pageBuilder: (c, s) => _fadeSlidePage(const PremiumScreen(), s)),
  ],
);
