import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/widgets/constrained_page.dart';
import '../../../core/widgets/sparkle_ui.dart';
import '../../../core/constants/app_colors.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ConstrainedPage(
        maxWidth: 680,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SparkleIconTile(
              icon: Icons.health_and_safety_outlined,
              size: 56,
            ),
            const SizedBox(height: 28),
            Text(
              'Your health story, organized with care',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Sparkle Lite helps you organize health information, notice changes over time, prepare for doctor visits, and keep sensitive details private.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            const _OnboardingValue(
              icon: Icons.timeline_outlined,
              title: 'Everything together',
              message: 'Track meaningful changes over time.',
              tint: AppColors.mintSoft,
            ),
            const SizedBox(height: 12),
            const _OnboardingValue(
              icon: Icons.lock_outline,
              title: 'Private by design',
              message: 'You control what is visible and shareable.',
              tint: AppColors.lavender,
            ),
            const SizedBox(height: 12),
            const _OnboardingValue(
              icon: Icons.medical_information_outlined,
              title: 'Better doctor conversations',
              message: 'Turn scattered details into an organized story.',
              tint: AppColors.blush,
            ),
            const SizedBox(height: 20),
            const SparkleCard(
              tint: AppColors.mint,
              child: Row(
                children: [
                  SparkleIconTile(
                    icon: Icons.info_outline,
                    color: Colors.white,
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Sparkle Lite does not diagnose medical conditions.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => context.go(AppRoutes.profileSetup),
              child: const Text('Set up my health profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingValue extends StatelessWidget {
  const _OnboardingValue({
    required this.icon,
    required this.title,
    required this.message,
    required this.tint,
  });
  final IconData icon;
  final String title, message;
  final Color tint;
  @override
  Widget build(BuildContext context) => SparkleCard(
    tint: tint,
    child: Row(
      children: [
        SparkleIconTile(icon: icon, color: Colors.white.withValues(alpha: .72)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 3),
              Text(message),
            ],
          ),
        ),
      ],
    ),
  );
}
