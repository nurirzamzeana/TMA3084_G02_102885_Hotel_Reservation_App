// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part A3: Save reservations to Cloud Firestore

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Error that the UI can show to the user as plain text.
class ReservationException implements Exception {
  const ReservationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The UI only knows this abstract class, so tests can use a fake service.
abstract class ReservationService {
  Future<void> saveReservation({
    required String guestName,
    required String phone,
    required DateTime checkIn,
    required int guests,
    required String roomType,
    required bool breakfast,
  });
}

/// Turns a date into text like 2026-12-20, the format stored in Firestore.
String isoDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

class FirebaseReservationService implements ReservationService {
    FirebaseReservationService({this._firestore});

  final FirebaseFirestore? _firestore;

  // Looked up only when a reservation is saved, so creating this object
  // never needs Firebase to be initialised.
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> saveReservation({
    required String guestName,
    required String phone,
    required DateTime checkIn,
    required int guests,
    required String roomType,
    required bool breakfast,
  }) async {
    try {
      await _db.collection('reservations').add({
        'guest_name': guestName,
        'phone': phone,
        'check_in': isoDate(checkIn),
        'guests': guests,
        'room_type': roomType,
        'breakfast': breakfast,
        'created_at': FieldValue.serverTimestamp(),
      }).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const ReservationException(
        'Could not reach the server. Check your internet and try again.',
      );
    } on FirebaseException catch (e) {
      throw ReservationException(_messageFor(e.code));
    }
  }

  static String _messageFor(String code) {
    switch (code) {
      case 'permission-denied':
        return 'Please create an account first (person icon at the top), '
            'then try again.';
      case 'unavailable':
        return 'No internet connection. Please try again.';
      default:
        return 'Could not save the booking. Please try again.';
    }
  }
}