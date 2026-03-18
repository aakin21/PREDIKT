import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Screens — auth
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/landing_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/onboarding_username_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/providers/auth_provider.dart';

// Screens — main
import '../../features/events/presentation/screens/home_screen.dart';
import '../../features/events/presentation/screens/event_detail_screen.dart';
import '../../features/events/presentation/screens/explore_screen.dart';
import '../../features/proposals/presentation/screens/proposals_screen.dart';
import '../../features/leaderboard/presentation/screens/leaderboard_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/profile/presentation/screens/legal_screen.dart';
import '../../features/admin/presentation/screens/admin_screen.dart';

import '../widgets/main_scaffold.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) => notifier.redirect(state),
    routes: [
      GoRoute(path: '/splash',              builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/landing',             builder: (_, __) => const LandingScreen()),
      GoRoute(path: '/login',               builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register',            builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/onboarding/username', builder: (_, __) => const OnboardingUsernameScreen()),
      GoRoute(path: '/forgot-password',     builder: (_, __) => const ForgotPasswordScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => MainScaffold(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
            GoRoute(
              path: '/events/:id',
              builder: (_, s) => EventDetailScreen(id: s.pathParameters['id']!),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/explore', builder: (_, __) => const ExploreScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/proposals', builder: (_, __) => const ProposalsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/leaderboard', builder: (_, __) => const LeaderboardScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile',  builder: (_, __) => const ProfileScreen()),
            GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
            GoRoute(path: '/privacy',  builder: (_, __) => const LegalScreen(type: LegalType.privacy)),
            GoRoute(path: '/terms',    builder: (_, __) => const LegalScreen(type: LegalType.terms)),
          ]),
        ],
      ),
      GoRoute(
        path: '/admin',
        redirect: (_, state) {
          final user = Supabase.instance.client.auth.currentUser;
          final isAdmin = user?.appMetadata['is_admin'] == true;
          return isAdmin ? null : '/home';
        },
        builder: (_, __) => const AdminScreen(),
      ),
    ],
  );
});

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen(authStateProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;

  final _publicRoutes = {
    '/landing', '/login', '/register',
    '/forgot-password', '/onboarding/username',
  };

  String? redirect(GoRouterState state) {
    final session = Supabase.instance.client.auth.currentSession;
    final isAuth  = session != null;
    final loc     = state.matchedLocation;

    if (loc == '/splash') return null;
    if (!isAuth && !_publicRoutes.contains(loc)) return '/landing';
    if (isAuth  &&  _publicRoutes.contains(loc)) return '/home';
    return null;
  }
}
