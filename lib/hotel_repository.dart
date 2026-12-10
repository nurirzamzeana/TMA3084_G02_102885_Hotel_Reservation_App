// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part B: read the hotels collection from Firestore

import 'package:cloud_firestore/cloud_firestore.dart';

import 'hotel.dart';

/// Error that the UI can show to the user as plain text.
class HotelException implements Exception {
  const HotelException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The map only knows this abstract class, so tests can use a fake.
abstract class HotelRepository {
  Stream<List<Hotel>> watchHotels();
}

class FirebaseHotelRepository implements HotelRepository {
  FirebaseHotelRepository({this._firestore});

  final FirebaseFirestore? _firestore;

  // Looked up only when the stream starts, so creating this object
  // never needs Firebase to be initialised.
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  @override
  Stream<List<Hotel>> watchHotels() async* {
    try {
      await for (final snapshot in _db.collection('hotels').snapshots()) {
        yield snapshot.docs
            .map((doc) => Hotel.fromMap(doc.id, doc.data()))
            .whereType<Hotel>()
            .toList();
      }
    } on FirebaseException catch (e) {
      throw HotelException(_messageFor(e.code));
    }
  }

  static String _messageFor(String code) {
    switch (code) {
      case 'permission-denied':
        return 'Please create an account first (person icon on the booking '
            'screen) to see the hotels.';
      case 'unavailable':
        return 'No internet connection. Please try again.';
      default:
        return 'Could not load the hotels.';
    }
  }
}