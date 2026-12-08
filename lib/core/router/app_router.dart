import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/ui/login_screen.dart';
import '../../features/calendar/ui/calendar_screen.dart';
import '../../features/courses/ui/course_detail_screen.dart';
import '../../features/courses/ui/course_form_screen.dart';
import '../../features/courses/ui/course_list_screen.dart';
import '../../features/flashcards/ui/flashcard_form_screen.dart';
import '../../features/flashcards/ui/flashcards_screen.dart';
import '../../features/flashcards/ui/study_screen.dart';
import '../../features/notes/ui/note_editor_screen.dart';
import '../../features/notes/ui/notes_screen.dart';
import '../../features/notifications/ui/notification_settings_screen.dart';
import '../../features/profile/ui/profile_screen.dart';
import '../../features/progress/ui/progress_screen.dart';
import '../../features/search/domain/search.dart';
import '../../features/search/ui/search_screen.dart';
import '../../features/tasks/ui/task_form_screen.dart';
import '../../features/tasks/ui/tasks_screen.dart';
import '../ui/home_shell.dart';

/// Navigator akar: layar penuh (form, editor) dibuka di sini, di luar shell tab.
final rootNavigatorKey = GlobalKey<NavigatorState>();

Page<void> materialPage(GoRouterState s, Widget child) => MaterialPage<void>(key: s.pageKey, child: child);

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

GoRoute _tab(String path, Widget child, {List<RouteBase> routes = const []}) =>
    GoRoute(path: path, pageBuilder: (c, s) => materialPage(s, child), routes: routes);

/// Rute layar penuh (tanpa bottom nav), dibuka di navigator akar.
GoRoute fullScreen(String path, Widget Function(GoRouterState s) build, {List<RouteBase> routes = const []}) => GoRoute(
  path: path,
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (c, s) => materialPage(s, build(s)),
  routes: routes,
);

/// Ubah rute mentah dari widget menjadi rute aplikasi; null bila bukan rute widget.
String? _widgetPathToRoute(Uri uri) {
  final seg = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (seg.isEmpty) return null;
  final id = seg.length > 1 ? Uri.encodeComponent(seg[1]) : null;
  return switch (seg.first) {
    'new-task' => '/tasks/new',
    'task' when id != null => '/tasks/$id',
    'course' => '/calendar/courses',
    _ => null,
  };
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  final refresh = _StreamListenable(auth.authStateChanges());
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/tasks',
    refreshListenable: refresh,
    redirect: (context, state) {
      // Pengaman: alamat dari widget (mis. /new-task, /task/<id>) yang sampai sebagai rute.
      final widgetRoute = _widgetPathToRoute(state.uri);
      if (widgetRoute != null) return widgetRoute;
      final loggedIn = auth.currentUser != null;
      final atLogin = state.matchedLocation == '/login';
      if (!loggedIn) return atLogin ? null : '/login';
      if (atLogin) return '/tasks';
      return null;
    },
    routes: [
      GoRoute(path: '/login', pageBuilder: (c, s) => materialPage(s, const LoginScreen())),
      fullScreen(
        '/search',
        (s) => SearchScreen(
          initialType: SearchType.values.where((t) => t.name == s.uri.queryParameters['type']).firstOrNull,
        ),
      ),
      fullScreen('/progress', (_) => const ProgressScreen()),
      fullScreen(
        '/courses',
        (_) => const CourseListScreen(),
        routes: [
          fullScreen('new', (_) => const CourseFormScreen()),
          fullScreen(
            ':id',
            (s) => CourseDetailScreen(courseId: s.pathParameters['id']!),
            routes: [
              fullScreen('edit', (s) => CourseFormScreen(courseId: s.pathParameters['id'])),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        pageBuilder: (c, s, shell) => materialPage(s, HomeShell(shell: shell)),
        branches: [
          StatefulShellBranch(
            routes: [
              _tab(
                '/tasks',
                const TasksScreen(),
                routes: [
                  fullScreen('new', (_) => const TaskFormScreen()),
                  fullScreen(':id', (s) => TaskFormScreen(taskId: s.pathParameters['id'])),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _tab(
                '/calendar',
                const CalendarScreen(),
                routes: [
                  fullScreen(
                    'courses',
                    (_) => const CourseListScreen(),
                    routes: [
                      fullScreen('new', (_) => const CourseFormScreen()),
                      fullScreen(
                        ':id',
                        (s) => CourseDetailScreen(courseId: s.pathParameters['id']!),
                        routes: [
                          fullScreen('edit', (s) => CourseFormScreen(courseId: s.pathParameters['id'])),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _tab(
                '/flashcards',
                const FlashcardsScreen(),
                routes: [
                  fullScreen('new', (_) => const FlashcardFormScreen()),
                  fullScreen(
                    'study',
                    (s) => StudyScreen(
                      courseId: s.uri.queryParameters['course'],
                      examEve: s.uri.queryParameters['mode'] == 'exam',
                    ),
                  ),
                  fullScreen(':id', (s) => FlashcardFormScreen(cardId: s.pathParameters['id'])),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _tab(
                '/notes',
                const NotesScreen(),
                routes: [
                  fullScreen('new', (_) => const NoteEditorScreen()),
                  fullScreen(':id', (s) => NoteEditorScreen(noteId: s.pathParameters['id'])),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _tab(
                '/profile',
                const ProfileScreen(),
                routes: [fullScreen('notifications', (_) => const NotificationSettingsScreen())],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});