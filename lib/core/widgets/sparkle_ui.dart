import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../responsive/responsive_layout.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';

class SparklePageHeader extends StatelessWidget {
  const SparklePageHeader({
    required this.title,
    this.subtitle,
    this.icon,
    this.action,
    super.key,
  });
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          SparkleIconTile(icon: icon!),
          const SizedBox(height: AppSpacing.md),
        ],
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle!, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ],
    );
    if (!context.isTablet || action == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          copy,
          if (action != null) ...[
            const SizedBox(height: AppSpacing.md),
            action!,
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: copy),
        const SizedBox(width: AppSpacing.xl),
        action!,
      ],
    );
  }
}

class SparkleCard extends StatelessWidget {
  const SparkleCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.tint,
    this.onTap,
    super.key,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? tint;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: tint ?? AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      border: Border.all(
        color: tint == null ? AppColors.border : Colors.transparent,
      ),
      boxShadow: tint == null ? AppShadows.soft : null,
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        hoverColor: AppColors.mintSoft,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

class SparkleIconTile extends StatelessWidget {
  const SparkleIconTile({
    required this.icon,
    this.color = AppColors.mint,
    this.size = 42,
    super.key,
  });
  final IconData icon;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.medium),
    ),
    child: Icon(icon, size: size * .5, color: AppColors.darkTeal),
  );
}

class SparkleEmptyState extends StatelessWidget {
  const SparkleEmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    super.key,
  });
  final IconData icon;
  final String title, message;
  final Widget? action;
  @override
  Widget build(BuildContext context) => SparkleCard(
    tint: AppColors.mintSoft,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Column(
        children: [
          SparkleIconTile(icon: icon, size: 54),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: AppSpacing.xl),
            action!,
          ],
        ],
      ),
    ),
  );
}

class SparkleSettingTile extends StatelessWidget {
  const SparkleSettingTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    super.key,
  });
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    title: Text(title, style: Theme.of(context).textTheme.titleMedium),
    subtitle: Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: Text(subtitle),
    ),
    value: value,
    onChanged: onChanged,
  );
}

class SparkleBackButton extends StatelessWidget {
  const SparkleBackButton({required this.fallbackRoute, super.key});
  final String fallbackRoute;
  @override
  Widget build(BuildContext context) => BackButton(
    onPressed: () {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(fallbackRoute);
      }
    },
  );
}

class SparkleLoadingState extends StatefulWidget {
  const SparkleLoadingState({this.lines = 3, super.key});
  final int lines;
  @override
  State<SparkleLoadingState> createState() => _SparkleLoadingStateState();
}

class _SparkleLoadingStateState extends State<SparkleLoadingState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.lines; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Container(
                height: i == 0 ? 104 : 76,
                decoration: BoxDecoration(
                  color: Color.lerp(
                    AppColors.surfaceContainer,
                    AppColors.mintSoft,
                    _controller.value,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class SparkleErrorState extends StatelessWidget {
  const SparkleErrorState({
    this.onRetry,
    this.message = 'Your information is safe. Try again when you’re ready.',
    super.key,
  });
  final VoidCallback? onRetry;
  final String message;
  @override
  Widget build(BuildContext context) => SparkleEmptyState(
    icon: Icons.cloud_off_outlined,
    title: 'Something didn’t load',
    message: message,
    action: onRetry == null
        ? null
        : OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
  );
}
