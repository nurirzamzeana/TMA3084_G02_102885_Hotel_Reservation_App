// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part C: FirebaseAuthService with a mock FirebaseAuth

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth_service.dart';
import 'package:mock_exceptions/mock_exceptions.dart';

void main() {
  group('TMA3084 G02 102885 - FirebaseAuthService', () {
    test('signUp returns the registered email', () async {
      final service = FirebaseAuthService(auth: MockFirebaseAuth());
      final email = await service.signUp(
        email: 'test102885@example.com',
        password: 'secret1',
      );
      expect(email, 'test102885@example.com');
    });

    const messages = {
      'email-already-in-use': 'This email is already registered.',
      'invalid-email': 'Please enter a valid email address.',
      'weak-password': 'Password is too weak. Use at least 6 characters.',
      'operation-not-allowed':
          'Email/Password sign-in is not enabled in Firebase.',
      'network-request-failed': 'No internet connection. Please try again.',
      'some-other-code': 'Sign-up failed. Please try again.',
    };

    messages.forEach((code, message) {
      test('maps $code to a friendly message', () async {
        final auth = MockFirebaseAuth();
        whenCalling(
          Invocation.method(
            #createUserWithEmailAndPassword,
            null,
            {#email: 'a@example.com', #password: 'secret1'},
          ),
        ).on(auth).thenThrow(FirebaseAuthException(code: code));

        final service = FirebaseAuthService(auth: auth);
        await expectLater(
          service.signUp(email: 'a@example.com', password: 'secret1'),
          throwsA(
            isA<AuthException>().having((e) => e.message, 'message', message),
          ),
        );
      });
    });
  });
}