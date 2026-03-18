import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String? authGuard(GoRouterState state) {
  final session = Supabase.instance.client.auth.currentSession;
  final isAuth = session != null;
  final location = state.matchedLocation;

  final publicRoutes = ['/landing', '/login', '/register', '/forgot-password', '/onboarding/username'];
  final isPublic = publicRoutes.contains(location);

  if (!isAuth && !isPublic && location != '/splash') {
    return '/landing';
  }
  return null;
}

String? adminGuard(BuildContext? context, GoRouterState state) {
  final user = Supabase.instance.client.auth.currentUser;
  final isAdmin = user?.appMetadata['is_admin'] == true;
  if (!isAdmin) return '/home';
  return null;
}
