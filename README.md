# Sparkle Lite

Sparkle Lite is a Flutter mobile and web foundation for a private, supportive
women's and family health experience. The current implementation includes
email/password authentication, onboarding and health-profile setup,
privacy-first defaults, and period and symptom tracking.

## Architecture

The project uses a feature-first structure:

- `app/` owns application and routing configuration.
- `core/` contains shared design tokens, theme, responsive utilities, and
  reusable widgets.
- `features/` contains product areas; the current welcome experience lives in
  the onboarding feature.
- `services/` is reserved for future external integrations as they become
  necessary.

## Stack

- Flutter and Dart
- Riverpod for state and dependency management
- GoRouter for centralized navigation
- Firebase Authentication
- Firestore persistence for user-owned profiles, privacy settings, and symptom
  logs
- Flutter Test and Mocktail for testing

Firebase is initialized with generated platform configuration. Firestore
security rules restrict profile, privacy, and symptom-log data to its owner.
