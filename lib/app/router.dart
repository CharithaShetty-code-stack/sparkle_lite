import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/health_records/presentation/screens/health_record_detail_screen.dart';
import '../features/health_records/presentation/screens/health_records_screen.dart';
import '../features/health_records/presentation/screens/upload_health_record_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/profile/presentation/profile_setup_screen.dart';
import '../features/profile/providers/profile_providers.dart';
import '../features/symptom_tracker/presentation/screens/symptom_form_screen.dart';
import '../features/symptom_tracker/presentation/screens/symptom_history_screen.dart';
import '../features/wellness/presentation/product_screens.dart';
import 'app_shell.dart';

abstract final class AppRoutes {
  static const welcome = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const onboarding = '/onboarding';
  static const profileSetup = '/profile-setup';
  static const dashboard = '/dashboard';
  static const symptoms = '/symptoms';
  static const addSymptom = '/symptoms/add';
  static const records = '/records';
  static const uploadRecord = '/records/upload';
  static const timeline = '/timeline';
  static const insights = '/insights';
  static const doctorVisit = '/doctor-visit';
  static const privacy = '/privacy';
  static const notifications = '/notifications';
  static const family = '/family';
  static const profile = '/profile';
  static const editHealthProfile = '/profile-setup?edit=true';

  static String editSymptom(String logId) => '/symptoms/$logId/edit';
  static String healthRecord(String recordId) => '/records/$recordId';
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
        final editingProfile =
            location == AppRoutes.profileSetup &&
            state.uri.queryParameters['edit'] == 'true';
        if (location == AppRoutes.profileSetup && !editingProfile) {
          return AppRoutes.dashboard;
        }
        final completedRoute =
            location != AppRoutes.welcome &&
            location != AppRoutes.login &&
            location != AppRoutes.signup &&
            location != AppRoutes.onboarding;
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
      ShellRoute(
        builder: (_, _, child) => AppShell(child: child),
        routes: [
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
          GoRoute(
            path: AppRoutes.records,
            builder: (_, _) => const HealthRecordsScreen(),
          ),
          GoRoute(
            path: AppRoutes.uploadRecord,
            builder: (_, _) => const UploadHealthRecordScreen(),
          ),
          GoRoute(
            path: '/records/:recordId',
            builder: (_, state) => HealthRecordDetailScreen(
              recordId: state.pathParameters['recordId']!,
            ),
          ),
          GoRoute(
            path: AppRoutes.timeline,
            builder: (_, _) => const TimelineScreen(),
          ),
          GoRoute(
            path: AppRoutes.insights,
            builder: (_, _) => const InsightsScreen(),
          ),
          GoRoute(
            path: AppRoutes.doctorVisit,
            builder: (_, _) => const DoctorVisitScreen(),
          ),
          GoRoute(
            path: AppRoutes.privacy,
            builder: (_, _) => const PrivacyScreen(),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            builder: (_, _) => const NotificationsScreen(),
          ),
          GoRoute(
            path: AppRoutes.family,
            builder: (_, _) => const FamilyScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, _) => const ProfileHubScreen(),
          ),
        ],
      ),
    ],
  );
});
