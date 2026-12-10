// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part C: Hotel model and repository with fake Firestore

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel.dart';
import 'package:hotel_reservation_app/hotel_repository.dart';

void main() {
  group('TMA3084 G02 102885 - Hotel model', () {
    test('fromMap reads every field', () {
      final hotel = Hotel.fromMap('abc', {
        'name': 'Aurelia Residences Samarahan',
        'city': 'Kota Samarahan',
        'price_per_night': 120,
        'latitude': 1.45502,
        'longitude': 110.45881,
      });
      expect(hotel, isNotNull);
      expect(hotel!.id, 'abc');
      expect(hotel.name, 'Aurelia Residences Samarahan');
      expect(hotel.pricePerNight, 120);
      expect(hotel.position.latitude, 1.45502);
      expect(hotel.position.longitude, 110.45881);
    });

    test('fromMap fills in defaults and accepts whole numbers', () {
      final hotel = Hotel.fromMap('x', {'latitude': 1, 'longitude': 2});
      expect(hotel, isNotNull);
      expect(hotel!.name, 'Hotel');
      expect(hotel.city, '');
      expect(hotel.pricePerNight, 0);
      expect(hotel.latitude, 1.0);
      expect(hotel.longitude, 2.0);
    });

    test('fromMap returns null without usable coordinates', () {
      expect(Hotel.fromMap('x', {'name': 'No coordinates'}), isNull);
      expect(
        Hotel.fromMap('x', {'latitude': 'abc', 'longitude': 110.4}),
        isNull,
      );
    });

    test('label shows whole prices and two-decimal prices', () {
      const whole = Hotel(
        id: '1',
        name: 'A',
        city: 'Kuching',
        pricePerNight: 120,
        latitude: 1,
        longitude: 1,
      );
      const decimal = Hotel(
        id: '2',
        name: 'B',
        city: 'Serian',
        pricePerNight: 140.5,
        latitude: 1,
        longitude: 1,
      );
      expect(whole.label, 'A\nKuching, RM 120 per night');
      expect(decimal.label, 'B\nSerian, RM 140.50 per night');
    });
  });

  group('TMA3084 G02 102885 - hotel repository', () {
    test('returns hotels with coordinates and skips the others', () async {
      final db = FakeFirebaseFirestore();
      await db.collection('hotels').add({
        'name': 'Aurelia Residences Samarahan',
        'city': 'Kota Samarahan',
        'price_per_night': 120,
        'latitude': 1.45502,
        'longitude': 110.45881,
      });
      await db.collection('hotels').add({
        'name': 'No coordinates yet',
        'city': 'Serian',
        'price_per_night': 110,
      });

      final hotels =
          await FirebaseHotelRepository(firestore: db).watchHotels().first;

      expect(hotels.length, 1);
      expect(hotels.single.name, 'Aurelia Residences Samarahan');
      expect(hotels.single.latitude, 1.45502);
    });

    test('HotelException shows its message', () {
      expect(const HotelException('Hotels unavailable').toString(),
          'Hotels unavailable');
    });
  });
}