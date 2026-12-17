import 'package:go_router/go_router.dart';

import '../../domain/models/user.dart';
import '../../ui/core/view_models/session_view_model.dart';
import '../../ui/features/adjustments/views/adjustments_view.dart';
import '../../ui/features/adjustments/views/new_adjustment_view.dart';
import '../../ui/features/team/views/team_view.dart';
import '../../ui/features/auth/views/login_view.dart';
import '../../ui/features/history/views/history_view.dart';
import '../../ui/features/journey/views/today_view.dart';
import '../../ui/features/settings/views/settings_view.dart';
import '../../ui/features/shell/views/shell_view.dart';
import 'routes.dart';
import '../../enums/user_role.dart';

export 'routes.dart';

GoRouter createRouter(SessionViewModel session) {
  List<String> tabsFor(User? user) {
    return [
      Routes.today,
      Routes.history,
      Routes.adjustments,
      if (user?.role == UserRole.manager) Routes.team,
      Routes.settings,
    ];
  }

  return GoRouter(
    initialLocation: Routes.today,
    refreshListenable: session,
    redirect: (context, state) {
      final signedIn = session.user != null;
      final atLogin = state.matchedLocation == Routes.login;
      if (!signedIn) return atLogin ? null : Routes.login;
      return atLogin ? Routes.today : null;
    },
    routes: [
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginView(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          final tabs = tabsFor(session.user);
          final index = tabs.indexWhere(
            (tab) => state.matchedLocation.startsWith(tab),
          );
          return ShellView(
            showTeam: tabs.contains(Routes.team),
            selectedIndex: index < 0 ? 0 : index,
            onSelected: (index) => context.go(tabs[index]),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: Routes.today,
            builder: (context, state) => const TodayView(),
          ),
          GoRoute(
            path: Routes.history,
            builder: (context, state) => const HistoryView(),
          ),
          GoRoute(
            path: Routes.adjustments,
            builder: (context, state) => const AdjustmentsView(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const NewAdjustmentView(),
              ),
            ],
          ),
          GoRoute(
            path: Routes.team,
            builder: (context, state) => const TeamView(),
          ),
          GoRoute(
            path: Routes.settings,
            builder: (context, state) => const SettingsView(),
          ),
        ],
      ),
    ],
  );
}
