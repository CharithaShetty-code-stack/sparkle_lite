import 'package:flutter/material.dart';

import '../../../core/widgets/constrained_page.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/sparkle_ui.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({
    required this.title,
    required this.subtitle,
    required this.child,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ConstrainedPage(
        maxWidth: 1120,
        child: context.isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(child: _AuthBrandPanel()),
                  const SizedBox(width: 72),
                  SizedBox(
                    width: 440,
                    child: _AuthForm(
                      title: title,
                      subtitle: subtitle,
                      child: child,
                    ),
                  ),
                ],
              )
            : _AuthForm(title: title, subtitle: subtitle, child: child),
      ),
    );
  }
}

class _AuthForm extends StatelessWidget {
  const _AuthForm({
    required this.title,
    required this.subtitle,
    required this.child,
  });
  final String title, subtitle;
  final Widget child;
  @override
  Widget build(BuildContext context) => SparkleCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SparkleIconTile(icon: Icons.spa_outlined, size: 48),
        const SizedBox(height: 24),
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 28),
        child,
      ],
    ),
  );
}

class _AuthBrandPanel extends StatelessWidget {
  const _AuthBrandPanel();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'SPARKLE LITE',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Your health,\ngently organized.',
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontSize: 44),
        ),
        const SizedBox(height: 20),
        Text(
          'A private place to notice meaningful changes, keep records together, and prepare for better doctor conversations.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 28),
        const Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _TrustPill(Icons.lock_outline, 'Private by design'),
            _TrustPill(Icons.auto_awesome, 'Educational only'),
          ],
        ),
      ],
    ),
  );
}

class _TrustPill extends StatelessWidget {
  const _TrustPill(this.icon, this.label);
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
    decoration: BoxDecoration(
      color: AppColors.mint,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: AppColors.darkTeal),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.darkTeal,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    required this.label,
    required this.validator,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String> validator;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscured,
      validator: widget.validator,
      autofillHints: const [AutofillHints.password],
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        labelText: widget.label,
        suffixIcon: IconButton(
          tooltip: _obscured ? 'Show password' : 'Hide password',
          onPressed: () => setState(() => _obscured = !_obscured),
          icon: Icon(
            _obscured
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
    );
  }
}
