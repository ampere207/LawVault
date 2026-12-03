import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lawvault_mobile/app/config.dart';
import 'package:lawvault_mobile/features/capture/presentation/capture_screen.dart';
import 'package:lawvault_mobile/features/dev_gallery/presentation/gallery_screen.dart';
import 'package:lawvault_mobile/features/map/presentation/map_screen.dart';
import 'package:lawvault_mobile/features/me/presentation/me_screen.dart';
import 'package:lawvault_mobile/features/queue/presentation/queue_screen.dart';
import 'package:lawvault_mobile/features/shell/presentation/home_shell.dart';
import 'package:lawvault_mobile/features/shell/presentation/splash_screen.dart';
import 'package:lawvault_mobile/features/tasks/presentation/tasks_screen.dart';
import 'package:material_ui/material_ui.dart';

abstract final class Routes {
  static const splash = '/';
  static const tasks = '/tasks';
  static const map = '/map';
  static const capture = '/capture';
  static const queue = '/queue';
  static const me = '/me';
  static const gallery = '/dev/gallery';
}

/// go_router with a stateful bottom-nav shell (spec §19.5). Role guards arrive with auth in P1.1.
final routerProvider = Provider<GoRouter>((ref) {
  final config = ref.watch(appConfigProvider);
  Page<void> fade(Widget child) => NoTransitionPage(child: child);
  return GoRouter(
    initialLocation: Routes.splash,
    redirect: (context, state) =>
        !config.devRoutes && state.matchedLocation.startsWith('/dev')
        ? Routes.tasks
        : null,
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.tasks,
                pageBuilder: (_, _) => fade(const TasksScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.map,
                pageBuilder: (_, _) => fade(const MapScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.capture,
                pageBuilder: (_, _) => fade(const CaptureScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.queue,
                pageBuilder: (_, _) => fade(const QueueScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.me,
                pageBuilder: (_, _) => fade(const MeScreen()),
              ),
            ],
          ),
        ],
      ),
      if (config.devRoutes)
        GoRoute(path: Routes.gallery, builder: (_, _) => const GalleryScreen()),
    ],
  );
});
