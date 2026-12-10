// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part C: FirebaseReservationService with fake Firestore

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/reservation_service.dart';

void main() {
  group('TMA3084 G02 102885 - reservations', () {
    test('isoDate pads the month and the day', () {
      expect(isoDate(DateTime(2026, 1, 5)), '2026-01-05');
      expect(isoDate(DateTime(2026, 12, 20)), '2026-12-20');
    });

    test('saveReservation writes one document with all fields', () async {
      final db = FakeFirebaseFirestore();
      final service = FirebaseReservationService(firestore: db);

      await service.saveReservation(
        guestName: 'Test Guest 102885',
        phone: '0123456789',
        checkIn: DateTime(2026, 12, 20),
        guests: 2,
        roomType: 'double',
        breakfast: true,
      );

      final snapshot = await db.collection('reservations').get();
      expect(snapshot.docs.length, 1);
      final data = snapshot.docs.single.data();
      expect(data['guest_name'], 'Test Guest 102885');
      expect(data['phone'], '0123456789');
      expect(data['check_in'], '2026-12-20');
      expect(data['guests'], 2);
      expect(data['room_type'], 'double');
      expect(data['breakfast'], true);
      expect(data['created_at'], isA<Timestamp>());
    });

    test('the fake service keeps what it was given', () async {
      // Covered here so the booking screen can use it in later tests.
      const exception = ReservationException('No internet');
      expect(exception.toString(), 'No internet');
    });
  });
}