import 'package:go_router/go_router.dart';

import '../features/onboarding/presentation/welcome_screen.dart';

abstract final class AppRoutes {
  static const welcome = '/';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.welcome,
  routes: [
    GoRoute(
      path: AppRoutes.welcome,
      builder: (context, state) => const WelcomeScreen(),
    ),
  ],
);
