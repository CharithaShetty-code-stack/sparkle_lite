# Sparkle Lite

Sparkle Lite is a private women and family health companion demo for mobile,
tablet, and Flutter Web. It helps people organize symptoms, period entries,
health records, educational insights, and doctor-visit preparation without
presenting medical diagnoses.

## Current features

- Local demo authentication, onboarding, and a private health profile
- Symptom and period tracking with add, edit, and delete flows
- Health-record upload simulation, filtering, detail, and deletion
- Unified, filterable health timeline
- Deterministic, non-diagnostic mock health insights
- Doctor-visit summary generation, copy, and timeline saving
- Privacy and notification preferences
- Separate family profiles with add, edit, and delete flows
- Responsive mobile navigation and a desktop sidebar application shell
- Firebase Auth, Firestore, and Storage adapters retained for future use

## Architecture

The application uses a feature-first structure. `app/` owns centralized routing
and responsive application shells, `core/` contains design, responsive, and
local-storage foundations, and `features/` groups models, repositories,
providers, and presentation code by product area.

Riverpod supplies repositories and reactive screen state. GoRouter owns all
routes and redirect decisions. UI code depends on repository contracts rather
than Firebase calls.

## Local demo persistence

The default runtime is local demo mode. Shared preferences stores structured
JSON for account state, profile details, symptom logs, record metadata,
insights, doctor summaries, settings, and family members. Uploaded files are
represented by local metadata so the cross-platform demo remains reliable.
Fresh accounts begin empty. Existing Firebase repository adapters and platform
configuration remain in the repository and can be selected in a future data
mode without rebuilding the UI.

## Privacy decisions

- Sensitive dashboard details and generic reminder text default to enabled.
- Detailed notification text defaults to disabled and cannot conflict with the
  generic-text setting.
- Personal symptom and gynaecology history is never merged into family data.
- Insight wording is educational and uncertain, always carries a visible
  non-diagnostic disclaimer, and never calls an external medical AI.
- Friendly UI errors avoid exposing health data or backend exception details.

## Run and verify

```sh
flutter pub get
flutter run -d chrome
flutter test
flutter analyze
flutter build web
flutter build apk --debug
```
