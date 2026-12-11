// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part C: distance and nearest hotel

import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel.dart';
import 'package:hotel_reservation_app/location_service.dart';
import 'package:hotel_reservation_app/nearest_hotel.dart';

Hotel hotel(String name, double lat, double lng) => Hotel(
      id: name,
      name: name,
      city: 'Test',
      pricePerNight: 100,
      latitude: lat,
      longitude: lng,
    );

void main() {
  group('TMA3084 G02 102885 - distance', () {
    test('the same point is zero metres away', () {
      expect(distanceMetres(1.468, 110.429, 1.468, 110.429), 0);
    });

    test('one degree of latitude is about 111 km', () {
      expect(distanceMetres(0, 0, 1, 0), closeTo(111195, 100));
    });

    test('formatDistance uses metres and kilometres', () {
      expect(formatDistance(0), '0 m');
      expect(formatDistance(850.4), '850 m');
      expect(formatDistance(999.6), '1.0 km');
      expect(formatDistance(3626), '3.6 km');
    });
  });

  group('TMA3084 G02 102885 - nearest hotel', () {
    test('returns null when there are no hotels', () {
      expect(findNearestHotel(const [], 1.468, 110.429), isNull);
    });

    test('picks the closest of several hotels', () {
      final hotels = [
        hotel('Far', 1.1670, 110.5670),
        hotel('Near', 1.4660, 110.4280),
        hotel('Middle', 1.5270, 110.3696),
      ];
      final nearest = findNearestHotel(hotels, 1.4665, 110.4281);
      expect(nearest, isNotNull);
      expect(nearest!.hotel.name, 'Near');
      expect(nearest.metres, lessThan(200));
    });
  });

  group('TMA3084 G02 102885 - location messages', () {
    test('LocationException shows its message', () {
      const error = LocationException(LocationFailure.denied, 'Denied');
      expect(error.toString(), 'Denied');
      expect(error.failure, LocationFailure.denied);
    });

    test('UserLocation keeps the coordinates', () {
      const here = UserLocation(1.5, 110.3);
      expect(here.latitude, 1.5);
      expect(here.longitude, 110.3);
    });
  });
}