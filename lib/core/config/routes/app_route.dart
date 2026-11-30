import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_drivly/features/auth/presentation/pages/auth_page.dart';
import 'package:my_drivly/features/calendar/data/models/event_item.dart';
import 'package:my_drivly/features/calendar/presentation/pages/calendar_page.dart';
import 'package:my_drivly/features/calendar/presentation/pages/event_editor_page.dart';
import 'package:my_drivly/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:my_drivly/features/diary/data/models/diary_entry.dart';
import 'package:my_drivly/features/diary/presentation/pages/diary_editor_page.dart';
import 'package:my_drivly/features/diary/presentation/pages/diary_page.dart';
import 'package:my_drivly/features/notes/data/models/note_item.dart';
import 'package:my_drivly/features/notes/presentation/pages/note_editor_page.dart';
import 'package:my_drivly/features/notes/presentation/pages/notes_page.dart';
import 'package:my_drivly/features/routine/data/models/routine_item.dart';
import 'package:my_drivly/features/routine/presentation/pages/routine_editor_page.dart';
import 'package:my_drivly/features/routine/presentation/pages/routines_page.dart';
import 'package:my_drivly/features/shell/presentation/pages/main_page.dart';
import 'package:my_drivly/features/splash/presentation/pages/onboarding_page.dart';
import 'package:my_drivly/features/tasks/data/models/task_item.dart';
import 'package:my_drivly/features/tasks/presentation/pages/task_editor_page.dart';
import 'package:my_drivly/features/tasks/presentation/pages/tasks_page.dart';
import '../../../features/splash/presentation/pages/splash_page.dart';
import 'route_path.dart';

class AppRoute {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter _routerX = GoRouter(
    initialLocation: RoutePath.splashPagePath,
    navigatorKey: _rootNavigatorKey,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        name: RoutePath.splashPage,
        path: RoutePath.splashPagePath,
        builder: (context, state) => const SplashPage(),
      ),

      GoRoute(
        name: RoutePath.onboardingPage,
        path: RoutePath.onboardingPagePath,
        builder: (context, state) => const OnboardingPage(),
      ),

      GoRoute(
        name: RoutePath.loginPage,
        path: RoutePath.loginPagePath,
        builder: (context, state) => AuthPage(),
      ),

      // ---------- main shell (bottom nav) ----------
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainPage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RoutePath.dashboardPage,
                path: RoutePath.dashboardPath,
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RoutePath.diaryPage,
                path: RoutePath.diaryPath,
                builder: (context, state) => const DiaryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RoutePath.tasksPage,
                path: RoutePath.tasksPath,
                builder: (context, state) => const TasksPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RoutePath.notesPage,
                path: RoutePath.notesPath,
                builder: (context, state) => const NotesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RoutePath.calendarPage,
                path: RoutePath.calendarPath,
                builder: (context, state) => const CalendarPage(),
              ),
            ],
          ),
        ],
      ),

      // ---------- full-screen editors / sub pages ----------
      GoRoute(
        name: RoutePath.diaryEditorPage,
        path: RoutePath.diaryEditor,
        builder: (context, state) {
          final extra = state.extra;
          DiaryEntry? entry;
          String? dayKey;
          if (extra is DiaryEntry) {
            entry = extra;
          } else if (extra is Map) {
            entry = extra['entry'] as DiaryEntry?;
            dayKey = extra['dayKey']?.toString();
          }
          return DiaryEditorPage(entry: entry, dayKey: dayKey);
        },
      ),
      GoRoute(
        name: RoutePath.taskEditorPage,
        path: RoutePath.taskEditor,
        builder: (context, state) =>
            TaskEditorPage(task: state.extra as TaskItem?),
      ),
      GoRoute(
        name: RoutePath.noteEditorPage,
        path: RoutePath.noteEditor,
        builder: (context, state) =>
            NoteEditorPage(note: state.extra as NoteItem?),
      ),
      GoRoute(
        name: RoutePath.routinesPage,
        path: RoutePath.routinesPath,
        builder: (context, state) => const RoutinesPage(),
      ),
      GoRoute(
        name: RoutePath.routineEditorPage,
        path: RoutePath.routineEditor,
        builder: (context, state) =>
            RoutineEditorPage(routine: state.extra as RoutineItem?),
      ),
      GoRoute(
        name: RoutePath.eventEditorPage,
        path: RoutePath.eventEditor,
        builder: (context, state) {
          final extra = state.extra;
          EventItem? event;
          DateTime? date;
          if (extra is EventItem) {
            event = extra;
          } else if (extra is Map) {
            event = extra['event'] as EventItem?;
            final dk = extra['dayKey']?.toString();
            if (dk != null) date = DateTime.tryParse(dk);
          }
          return EventEditorPage(event: event, initialDate: date);
        },
      ),
    ],
    errorBuilder: (context, state) =>
        const Scaffold(body: Center(child: Text("Something went wrong"))),
  );

  static GoRouter get router => _routerX;
}
