// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/widgets/ok_bottom_nav_bar.dart';
import 'package:ok_agenda/core/widgets/ok_floating_add_button.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_screen.dart';
import 'package:ok_agenda/features/calendar/presentation/event_detail_screen.dart';
import 'package:ok_agenda/features/calendar/presentation/event_form_sheet.dart';
import 'package:ok_agenda/features/calendar/presentation/event_form_state.dart';
import 'package:ok_agenda/features/my_day/presentation/my_day_controller.dart';
import 'package:ok_agenda/features/my_day/presentation/my_day_screen.dart';
import 'package:ok_agenda/features/notes/presentation/note_editor_screen.dart';
import 'package:ok_agenda/features/notes/presentation/notes_screen.dart';
import 'package:ok_agenda/features/search/domain/search_models.dart';
import 'package:ok_agenda/features/search/presentation/search_screen.dart';
import 'package:ok_agenda/features/settings/presentation/calendars_settings_screen.dart';
import 'package:ok_agenda/features/settings/presentation/holidays_settings_screen.dart';
import 'package:ok_agenda/features/settings/presentation/settings_screen.dart';
import 'package:ok_agenda/features/settings/presentation/weather_settings_screen.dart';
import 'package:ok_agenda/features/tasks/presentation/task_detail_screen.dart';
import 'package:ok_agenda/features/tasks/presentation/tasks_screen.dart';
import 'package:ok_agenda/features/tasks/presentation/widgets/task_quick_add_sheet.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Declarative GoRouter configuration with a 4-tab [StatefulShellRoute.indexedStack]
/// (`01-ARCHITECTURE-TECHNIQUE.md` section 4).
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'rootNavigator',
  );
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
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
                    parentNavigatorKey: rootNavigatorKey,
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
                builder: (context, state) => const MyDayScreen(),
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
                    parentNavigatorKey: rootNavigatorKey,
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
                builder: (context, state) => const NotesScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => NoteEditorScreen(
                      initialFolderId: state.uri.queryParameters['folderId'],
                      linkedEventId: state.uri.queryParameters['linkedEventId'],
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        NoteEditorScreen(noteId: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final initialTab = SearchTab.fromQueryParam(
            state.uri.queryParameters['tab'],
          );
          return SearchScreen(initialTab: initialTab);
        },
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'calendars',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const CalendarsSettingsScreen(),
          ),
          GoRoute(
            path: 'holidays',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const HolidaysSettingsScreen(),
          ),
          GoRoute(
            path: 'weather',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const WeatherSettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/event/new',
        parentNavigatorKey: rootNavigatorKey,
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
        parentNavigatorKey: rootNavigatorKey,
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
  ref.onDispose(router.dispose);
  return router;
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

  void _handleFabPressed(BuildContext context, WidgetRef ref, int tabIndex) {
    switch (tabIndex) {
      case 0:
        context.push('/event/new');
      case 1:
        final showingTomorrow = ref
            .read(myDayControllerProvider)
            .showingTomorrow;
        if (showingTomorrow) {
          final now = ref.read(clockProvider).now();
          final start = DateTime(now.year, now.month, now.day + 1, 9, 0);
          final end = start.add(const Duration(hours: 1));
          final uri = Uri(
            path: '/event/new',
            queryParameters: <String, String>{
              'start': start.toUtc().toIso8601String(),
              'end': end.toUtc().toIso8601String(),
            },
          );
          context.push(uri.toString());
        } else {
          context.push('/event/new');
        }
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
        onPressed: () => _handleFabPressed(context, ref, currentIndex),
      ),
      bottomNavigationBar: OkBottomNavBar(
        currentIndex: currentIndex,
        todayDayNumber: todayDayNumber,
        onTap: (index) {
          if (index == currentIndex && index == 0) {
            ref.read(calendarControllerProvider.notifier).goToToday();
          } else if (index == currentIndex && index == 1) {
            ref.read(myDayControllerProvider.notifier).showToday();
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
