import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sparkle_lite/features/auth/data/auth_repository.dart';
import 'package:sparkle_lite/features/auth/presentation/login_screen.dart';
import 'package:sparkle_lite/features/auth/presentation/signup_screen.dart';
import 'package:sparkle_lite/features/health_records/data/models/health_record.dart';
import 'package:sparkle_lite/features/health_records/presentation/screens/health_records_screen.dart';
import 'package:sparkle_lite/features/health_records/presentation/screens/upload_health_record_screen.dart';
import 'package:sparkle_lite/features/health_records/providers/health_record_providers.dart';
import 'package:sparkle_lite/features/onboarding/presentation/welcome_screen.dart';
import 'package:sparkle_lite/features/profile/presentation/profile_setup_screen.dart';
import 'package:sparkle_lite/features/symptom_tracker/presentation/screens/symptom_form_screen.dart';
import 'package:sparkle_lite/features/symptom_tracker/presentation/screens/symptom_history_screen.dart';
import 'package:sparkle_lite/features/symptom_tracker/providers/symptom_providers.dart';

void main() {
  test('maps Firebase configuration errors to an actionable message', () {
    final error = FirebaseAuthException(code: 'configuration-not-found');

    expect(
      friendlyAuthError(error),
      'Email and password sign-in is not enabled for this app yet.',
    );
  });

  testWidgets('welcome screen renders its primary content', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    expect(find.text('Sparkle Lite'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(
      find.text('Your health information deserves privacy and care.'),
      findsOneWidget,
    );
  });

  testWidgets('login form validates required credentials', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
  });

  testWidgets('signup validates password confirmation', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SignupScreen())),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'person@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret1',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm password'),
      'different',
    );
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pump();
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('profile setup requires a preferred name', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ProfileSetupScreen())),
    );
    await tester.ensureVisible(find.byKey(const Key('saveProfile')));
    await tester.tap(find.byKey(const Key('saveProfile')));
    await tester.pump();
    expect(find.text('Preferred name is required.'), findsOneWidget);
  });

  testWidgets('add symptom form renders', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AddSymptomScreen())),
    );

    expect(find.text('New health log'), findsOneWidget);
    expect(find.text('Period'), findsOneWidget);
    expect(find.text('Pain'), findsOneWidget);
    expect(find.text('Save health log'), findsOneWidget);
  });

  testWidgets('symptom form validates required selections', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AddSymptomScreen())),
    );
    await tester.ensureVisible(find.byKey(const Key('saveSymptomLog')));
    await tester.tap(find.byKey(const Key('saveSymptomLog')));
    await tester.pump();

    expect(find.text('Select a period status.'), findsOneWidget);
    expect(find.text('Select a mood.'), findsOneWidget);
  });

  testWidgets('symptom history renders its no-log state', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          symptomLogsProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: const MaterialApp(home: SymptomHistoryScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('No health logs yet.'), findsOneWidget);
    expect(find.text('Log a symptom'), findsOneWidget);
  });

  testWidgets('health records empty state renders', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          healthRecordsProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: const MaterialApp(home: HealthRecordsScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('No health records yet.'), findsOneWidget);
    expect(find.text('Upload a health record'), findsOneWidget);
  });

  testWidgets('upload form validates missing file title and type', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: UploadHealthRecordScreen())),
    );
    await tester.ensureVisible(find.byKey(const Key('uploadHealthRecord')));
    await tester.tap(find.byKey(const Key('uploadHealthRecord')));
    await tester.pump();

    expect(find.text('Choose a health record file.'), findsOneWidget);
    expect(find.text('Record title is required.'), findsOneWidget);
    expect(find.text('Select a record type.'), findsOneWidget);
  });

  testWidgets('record type filter updates visible records', (tester) async {
    final records = [
      _testRecord('lab', 'Blood test', HealthRecordType.labReport),
      _testRecord('rx', 'Prescription note', HealthRecordType.prescription),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          healthRecordsProvider.overrideWith((ref) => Stream.value(records)),
        ],
        child: const MaterialApp(home: HealthRecordsScreen()),
      ),
    );
    await tester.pump();
    expect(find.text('Blood test'), findsOneWidget);
    expect(find.text('Prescription note'), findsOneWidget);

    await tester.tap(find.byKey(const Key('recordFilter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prescription').last);
    await tester.pumpAndSettle();

    expect(find.text('Blood test'), findsNothing);
    expect(find.text('Prescription note'), findsOneWidget);
  });
}

HealthRecord _testRecord(String id, String title, HealthRecordType type) {
  return HealthRecord(
    id: id,
    userId: 'user-1',
    title: title,
    recordType: type,
    recordDate: DateTime(2026, 8, 24),
    fileName: '$id.pdf',
    fileUrl: 'https://example.invalid/$id',
    storagePath: 'healthRecords/user-1/$id/$id.pdf',
    mimeType: 'application/pdf',
    fileSize: 1024,
    uploadStatus: HealthRecordUploadStatus.uploaded,
  );
}
