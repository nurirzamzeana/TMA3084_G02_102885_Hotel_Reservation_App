// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part A2: Firebase Authentication service

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// Error that the UI can show to the user as plain text.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The UI only knows this abstract class, so tests can use a fake service.
abstract class AuthService {
  /// Creates an account and returns the registered email address.
  Future<String> signUp({required String email, required String password});
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Future<String> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password)
          .timeout(const Duration(seconds: 20));
      return credential.user?.email ?? email;
    } on TimeoutException {
      throw const AuthException('The request took too long. Please try again.');
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }
  }

  static String _messageFor(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase.';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      default:
        return 'Sign-up failed. Please try again.';
    }
  }
}