import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/profile/presentation/profile_setup_screen.dart';
import '../features/profile/providers/profile_providers.dart';
import '../features/symptom_tracker/presentation/screens/symptom_form_screen.dart';
import '../features/symptom_tracker/presentation/screens/symptom_history_screen.dart';

abstract final class AppRoutes {
  static const welcome = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const onboarding = '/onboarding';
  static const profileSetup = '/profile-setup';
  static const dashboard = '/dashboard';
  static const symptoms = '/symptoms';
  static const addSymptom = '/symptoms/add';

  static String editSymptom(String logId) => '/symptoms/$logId/edit';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final profileState = ref.watch(currentProfileProvider);

  return GoRouter(
    initialLocation: AppRoutes.welcome,
    redirect: (context, state) {
      if (authState.isLoading || authState.hasError) return null;
      final user = authState.value;
      final location = state.matchedLocation;
      final publicRoute =
          location == AppRoutes.welcome ||
          location == AppRoutes.login ||
          location == AppRoutes.signup;

      if (user == null) return publicRoute ? null : AppRoutes.login;
      if (profileState.isLoading || profileState.hasError) return null;

      final profile = profileState.value;
      if (profile?.profileCompleted == true) {
        final completedRoute =
            location == AppRoutes.dashboard ||
            location == AppRoutes.symptoms ||
            location.startsWith('${AppRoutes.symptoms}/');
        return completedRoute ? null : AppRoutes.dashboard;
      }

      final setupRoute =
          location == AppRoutes.onboarding ||
          location == AppRoutes.profileSetup;
      return setupRoute ? null : AppRoutes.onboarding;
    },
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: AppRoutes.signup, builder: (_, _) => const SignupScreen()),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        builder: (_, _) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (_, _) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.symptoms,
        builder: (_, _) => const SymptomHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.addSymptom,
        builder: (_, _) => const AddSymptomScreen(),
      ),
      GoRoute(
        path: '/symptoms/:logId/edit',
        builder: (_, state) =>
            EditSymptomScreen(logId: state.pathParameters['logId']!),
      ),
    ],
  );
});
