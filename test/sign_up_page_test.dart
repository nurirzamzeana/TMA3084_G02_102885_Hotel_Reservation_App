// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part C: tests for the sign-up screen

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth_service.dart';
import 'package:hotel_reservation_app/sign_up_page.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Future<void> pumpPage(WidgetTester t, AuthService service) async {
  await t.pumpWidget(MaterialApp(home: SignUpPage(authService: service)));
}

Future<void> fillForm(
  WidgetTester t, {
  String email = 'test102885@example.com',
  String password = 'secret1',
  String confirm = 'secret1',
}) async {
  await t.enterText(find.widgetWithText(TextFormField, 'Email'), email);
  await t.enterText(find.widgetWithText(TextFormField, 'Password'), password);
  await t.enterText(
    find.widgetWithText(TextFormField, 'Confirm password'),
    confirm,
  );
}

void main() {
  group('TMA3084 G02 102885 - sign-up validators', () {
    test('email', () {
      expect(validateSignUpEmail(null), 'Please enter your email.');
      expect(validateSignUpEmail('   '), 'Please enter your email.');
      expect(validateSignUpEmail('not-an-email'),
          'Please enter a valid email address.');
      expect(validateSignUpEmail('a@example.com'), isNull);
    });

    test('password', () {
      expect(validateSignUpPassword(null), 'Please enter a password.');
      expect(validateSignUpPassword(''), 'Please enter a password.');
      expect(validateSignUpPassword('12345'),
          'Password must be at least 6 characters.');
      expect(validateSignUpPassword('123456'), isNull);
    });
  });

  group('TMA3084 G02 102885 - sign-up screen', () {
    testWidgets('shows a validation error for a bad email', (t) async {
      await pumpPage(t, FakeAuthService());
      await t.enterText(find.widgetWithText(TextFormField, 'Email'), 'abc');
      await t.pump();
      expect(find.text('Please enter a valid email address.'), findsOneWidget);
    });

    testWidgets('creates an account and shows the success state', (t) async {
      final fake = FakeAuthService();
      await pumpPage(t, fake);
      await fillForm(t, email: '  test102885@example.com ');
      await t.tap(find.text('Sign up'));
      await t.pumpAndSettle();
      expect(find.text('Account created'), findsOneWidget);
      expect(find.text('test102885@example.com'), findsOneWidget);
      expect(fake.lastEmail, 'test102885@example.com');
      expect(fake.lastPassword, 'secret1');
    });

    testWidgets('does not call the service when passwords differ', (t) async {
      final fake = FakeAuthService();
      await pumpPage(t, fake);
      await fillForm(t, confirm: 'different');
      await t.tap(find.text('Sign up'));
      await t.pumpAndSettle();
      expect(find.text('Passwords do not match.'), findsOneWidget);
      expect(fake.lastEmail, isNull);
    });

    testWidgets('shows the message of an AuthException', (t) async {
      await pumpPage(
        t,
        FakeAuthService(
          error: const AuthException('This email is already registered.'),
        ),
      );
      await fillForm(t);
      await t.tap(find.text('Sign up'));
      await t.pumpAndSettle();
      expect(find.text('This email is already registered.'), findsOneWidget);
      expect(find.text('Account created'), findsNothing);
    });

    testWidgets('shows a spinner while the account is created', (t) async {
      final gate = Completer<void>();
      await pumpPage(t, FakeAuthService(gate: gate));
      await fillForm(t);
      await t.tap(find.text('Sign up'));
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      gate.complete();
      await t.pumpAndSettle();
      expect(find.text('Account created'), findsOneWidget);
    });

    testWidgets('the eye icon shows and hides the password', (t) async {
      await pumpPage(t, FakeAuthService());
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
      await t.tap(find.byIcon(Icons.visibility_off));
      await t.pump();
      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });
  });
}