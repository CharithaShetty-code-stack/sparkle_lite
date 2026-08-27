import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/widgets/constrained_page.dart';
import '../../auth/providers/auth_providers.dart';
import '../../profile/data/health_profile.dart';
import '../../profile/providers/profile_providers.dart';
import '../../symptom_tracker/presentation/widgets/dashboard_symptom_section.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const _features = [
    (Icons.upload_file_outlined, 'Upload report'),
    (Icons.timeline_outlined, 'Health timeline'),
    (Icons.medical_information_outlined, 'Prepare doctor visit'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    return Scaffold(
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: Text('We could not load your profile. Please try again.'),
        ),
        data: (profile) => ConstrainedPage(
          maxWidth: 1000,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hello, ${profile?.nickname ?? 'there'}',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => ref.read(authRepositoryProvider).signOut(),
                    icon: const Icon(Icons.logout),
                    label: const Text('Log out'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                profile?.lifeStage.label ?? 'General wellness',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          profile?.hideSensitiveDashboardDetails == true
                              ? 'Sensitive dashboard details are hidden.'
                              : 'Your privacy preferences can be adjusted as your needs change.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const DashboardSymptomSection(),
              const SizedBox(height: 28),
              Text(
                'Coming next',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = context.isTablet ? 2 : 1;
                  const gap = 12.0;
                  final width =
                      (constraints.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final feature in _features)
                        SizedBox(
                          width: width,
                          child: Card(
                            child: ListTile(
                              enabled: false,
                              leading: Icon(feature.$1),
                              title: Text(feature.$2),
                              subtitle: const Text('Coming soon'),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
