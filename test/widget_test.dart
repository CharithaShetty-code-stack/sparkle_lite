import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sparkle_lite/features/auth/data/auth_repository.dart';
import 'package:sparkle_lite/features/auth/presentation/login_screen.dart';
import 'package:sparkle_lite/features/auth/presentation/signup_screen.dart';
import 'package:sparkle_lite/features/onboarding/presentation/welcome_screen.dart';
import 'package:sparkle_lite/features/profile/presentation/profile_setup_screen.dart';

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
}
