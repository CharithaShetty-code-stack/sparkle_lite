import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/widgets/constrained_page.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: ConstrainedPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _BrandMark(),
            SizedBox(height: context.isTablet ? 44 : 32),
            Text(
              'A private space for\nyour health journey.',
              style: theme.textTheme.displaySmall?.copyWith(
                fontSize: context.isTablet ? 48 : 38,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Bring the details of your health into one calm, organized place.',
              style: theme.textTheme.bodyLarge?.copyWith(fontSize: 17),
            ),
            SizedBox(height: context.isTablet ? 36 : 28),
            const _FeatureGrid(),
            const SizedBox(height: 24),
            const _PrivacyMessage(),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => context.go(AppRoutes.signup),
              child: const Text('Get Started'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.go(AppRoutes.login),
              child: const Text('I already have an account'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: AppColors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.spa_outlined,
            color: AppColors.primary,
            semanticLabel: 'Sparkle Lite logo',
          ),
        ),
        const SizedBox(width: 12),
        Text('Sparkle Lite', style: Theme.of(context).textTheme.headlineSmall),
      ],
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid();

  static const features = [
    (Icons.monitor_heart_outlined, 'Track symptoms'),
    (Icons.folder_copy_outlined, 'Keep health records together'),
    (Icons.timeline_outlined, 'Understand your health timeline'),
    (Icons.medical_information_outlined, 'Prepare for doctor visits'),
  ];

  @override
  Widget build(BuildContext context) {
    final columns = context.isTablet ? 2 : 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final feature in features)
              SizedBox(
                width: itemWidth,
                child: _FeatureCard(icon: feature.$1, label: feature.$2),
              ),
          ],
        );
      },
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyMessage extends StatelessWidget {
  const _PrivacyMessage();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline, color: AppColors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Your health information deserves privacy and care.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
