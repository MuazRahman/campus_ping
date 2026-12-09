import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../features/notices/presentation/screens/notices_screen.dart';

/// Centralized route configuration.
///
/// Only one route exists: expanding a notice happens inside its card, so
/// there is deliberately no detail route.
abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppConstants.noticesRoute,
    routes: <RouteBase>[
      GoRoute(
        path: AppConstants.noticesRoute,
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
  );
}
