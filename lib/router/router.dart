import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/main_navigation.dart';
import '../features/onboarding/login_screen.dart';
import '../features/onboarding/qr_scan_screen.dart';
import '../features/onboarding/register_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/plan/exercise_detail_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/appointments/appointments_screen.dart';
import '../features/chat/chat_list_screen.dart';
import '../features/chat/chat_screen.dart';
import '../features/profile/profile_screen.dart';
import '../providers/providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) {
      final loggedIn = ref.read(sessionProvider) != null;
      final isOnboarding = state.matchedLocation.startsWith('/onboarding');
      final isApp = state.matchedLocation.startsWith('/app');

      if (!loggedIn && isApp) return '/onboarding';
      if (loggedIn && isOnboarding) return '/app/plan';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const WelcomeScreen(),
        routes: [
          GoRoute(
            path: 'scan',
            builder: (context, state) => const QrScanScreen(),
          ),
          GoRoute(
            path: 'register',
            builder: (context, state) =>
                RegisterScreen(qrToken: state.extra as String?),
          ),
          GoRoute(
            path: 'login',
            builder: (context, state) => const LoginScreen(),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainNavigation(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/plan',
                builder: (context, state) => const PlanScreen(),
                routes: [
                  GoRoute(
                    path: 'exercise/:exerciseId',
                    builder: (context, state) => ExerciseDetailScreen(
                      exerciseId: state.pathParameters['exerciseId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/progress',
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/appointments',
                builder: (context, state) => const AppointmentsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/chat',
                builder: (context, state) => const ChatListScreen(),
                routes: [
                  GoRoute(
                    path: ':physioId',
                    builder: (context, state) => ChatScreen(
                      physioId: state.pathParameters['physioId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
