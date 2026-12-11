import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lawvault_mobile/app/config.dart';
import 'package:lawvault_mobile/features/alerts/presentation/alerts_screen.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:lawvault_mobile/features/auth/presentation/sign_in_screen.dart';
import 'package:lawvault_mobile/features/capture/presentation/capture_screen.dart';
import 'package:lawvault_mobile/features/dev_gallery/presentation/gallery_screen.dart';
import 'package:lawvault_mobile/features/legal/presentation/legal_screen.dart';
import 'package:lawvault_mobile/features/map/presentation/map_screen.dart';
import 'package:lawvault_mobile/features/me/presentation/me_screen.dart';
import 'package:lawvault_mobile/features/queue/presentation/queue_screen.dart';
import 'package:lawvault_mobile/features/shell/presentation/home_shell.dart';
import 'package:lawvault_mobile/features/shell/presentation/splash_screen.dart';
import 'package:lawvault_mobile/features/tasks/presentation/tasks_screen.dart';
import 'package:material_ui/material_ui.dart';

abstract final class Routes {
  static const splash = '/';
  static const signIn = '/sign-in';
  static const tasks = '/tasks';
  static const map = '/map';
  static const capture = '/capture';
  static const queue = '/queue';
  static const me = '/me';
  static const legal = '/legal';
  static const alerts = '/alerts';
  static const gallery = '/dev/gallery';
}

/// Where to send [location] for the given session. The splash decides on its own (it restores the session);
/// the dev-only gallery needs no session.
String? authRedirect(String location, AuthStatus status) {
  if (location == Routes.splash || location.startsWith('/dev')) return null;
  if (status == AuthStatus.signedIn) {
    return location == Routes.signIn ? Routes.tasks : null;
  }
  return location == Routes.signIn ? null : Routes.signIn;
}

/// go_router with a stateful bottom-nav shell (spec §19.5), guarded by the session.
final routerProvider = Provider<GoRouter>((ref) {
  final config = ref.watch(appConfigProvider);
  final status = ValueNotifier(ref.read(authControllerProvider).status);
  ref
    ..listen(authControllerProvider, (_, next) => status.value = next.status)
    ..onDispose(status.dispose);
  Page<void> fade(Widget child) => NoTransitionPage(child: child);
  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: status,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (!config.devRoutes && loc.startsWith('/dev')) return Routes.tasks;
      return authRedirect(loc, status.value);
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInScreen()),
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
      GoRoute(path: Routes.legal, builder: (_, _) => const LegalScreen()),
      GoRoute(path: Routes.alerts, builder: (_, _) => const AlertsScreen()),
      if (config.devRoutes)
        GoRoute(path: Routes.gallery, builder: (_, _) => const GalleryScreen()),
    ],
  );
});
