// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/widgets/ok_bottom_nav_bar.dart';
import 'package:ok_agenda/core/widgets/ok_floating_add_button.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_screen.dart';
import 'package:ok_agenda/features/calendar/presentation/event_detail_screen.dart';
import 'package:ok_agenda/features/calendar/presentation/event_form_sheet.dart';
import 'package:ok_agenda/features/calendar/presentation/event_form_state.dart';
import 'package:ok_agenda/features/tasks/presentation/task_detail_screen.dart';
import 'package:ok_agenda/features/tasks/presentation/tasks_screen.dart';
import 'package:ok_agenda/features/tasks/presentation/widgets/task_quick_add_sheet.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'rootNavigator',
);

/// Declarative GoRouter configuration with a 4-tab [StatefulShellRoute.indexedStack]
/// (`01-ARCHITECTURE-TECHNIQUE.md` section 4).
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/calendar',
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _OkNavigationShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/calendar',
                builder: (context, state) => const CalendarScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'event/:id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) {
                      final eventId = state.pathParameters['id'] ?? '';
                      final rawOccurrence =
                          state.uri.queryParameters['occurrence'];
                      final occurrence = rawOccurrence != null
                          ? DateTime.tryParse(rawOccurrence)
                          : null;
                      return EventDetailScreen(
                        eventId: eventId,
                        occurrenceStart: occurrence,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/my-day',
                builder: (context, state) =>
                    _PlaceholderTabScreen(title: context.l10n.navMyDay),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/tasks',
                builder: (context, state) => const TasksScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => TaskDetailScreen(
                      taskId: state.pathParameters['id'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/notes',
                builder: (context, state) =>
                    _PlaceholderTabScreen(title: context.l10n.navNotes),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => _PlaceholderRouteScreen(
                      title: context.l10n.noteEditorTitle,
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => _PlaceholderRouteScreen(
                      title: context.l10n.noteEditorTitle,
                      subtitle: state.pathParameters['id'],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            _PlaceholderRouteScreen(title: context.l10n.searchTitle),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            _PlaceholderRouteScreen(title: context.l10n.settingsTitle),
        routes: <RouteBase>[
          GoRoute(
            path: 'calendars',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => _PlaceholderRouteScreen(
              title: context.l10n.calendarManageCalendars,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/event/new',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final startParam = state.uri.queryParameters['start'];
          final endParam = state.uri.queryParameters['end'];
          final allDayParam = state.uri.queryParameters['allDay'];
          final args = EventFormArgs(
            initialStart: startParam != null
                ? DateTime.tryParse(startParam)
                : null,
            initialEnd: endParam != null ? DateTime.tryParse(endParam) : null,
            initialAllDay: allDayParam == 'true'
                ? true
                : (allDayParam == 'false' ? false : null),
          );
          return _createModalSheetPage(
            key: state.pageKey,
            child: EventFormSheet(args: args),
          );
        },
      ),
      GoRoute(
        path: '/event/:id/edit',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final eventId = state.pathParameters['id'] ?? '';
          final rawOccurrence = state.uri.queryParameters['occurrence'];
          final occurrence = rawOccurrence != null
              ? DateTime.tryParse(rawOccurrence)
              : null;
          return _createModalSheetPage(
            key: state.pageKey,
            child: EventFormSheet(
              args: EventFormArgs(
                eventId: eventId,
                occurrenceStart: occurrence,
              ),
            ),
          );
        },
      ),
    ],
  );
}

CustomTransitionPage<void> _createModalSheetPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    fullscreenDialog: true,
    transitionDuration: const Duration(milliseconds: 240),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final slide = Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return SlideTransition(position: slide, child: child);
    },
  );
}

class _OkNavigationShell extends ConsumerWidget {
  const _OkNavigationShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _handleFabPressed(BuildContext context, int tabIndex) {
    switch (tabIndex) {
      case 0:
      case 1:
        context.push('/event/new');
      case 2:
        showTaskQuickAddSheet(context);
      case 3:
        context.push('/notes/new');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayDayNumber = ref.watch(clockProvider).now().day;
    final currentIndex = navigationShell.currentIndex;

    return Scaffold(
      body: navigationShell,
      floatingActionButton: OkFloatingAddButton(
        onPressed: () => _handleFabPressed(context, currentIndex),
      ),
      bottomNavigationBar: OkBottomNavBar(
        currentIndex: currentIndex,
        todayDayNumber: todayDayNumber,
        onTap: (index) {
          if (index == currentIndex && index == 0) {
            ref.read(calendarControllerProvider.notifier).goToToday();
          }
          navigationShell.goBranch(
            index,
            initialLocation: index == currentIndex,
          );
        },
      ),
    );
  }
}

class _PlaceholderTabScreen extends StatelessWidget {
  const _PlaceholderTabScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return ColoredBox(
      color: colors.background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.comingSoonPlaceholder,
              style: TextStyle(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderRouteScreen extends StatelessWidget {
  const _PlaceholderRouteScreen({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(subtitle!, style: TextStyle(color: colors.textSecondary)),
            ],
          ],
        ),
      ),
    );
  }
}
