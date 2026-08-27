# Sparkle Lite

Sparkle Lite is a Flutter mobile and web foundation for a private, supportive
women's and family health experience. This milestone provides the application
shell and responsive welcome experience; health features and Firebase-backed
functionality are intentionally not implemented yet.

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
- Firebase packages for future authentication, database, and storage work
- Flutter Test and Mocktail for testing

Firebase is not initialized in this milestone, so the app remains runnable
without platform Firebase configuration.
