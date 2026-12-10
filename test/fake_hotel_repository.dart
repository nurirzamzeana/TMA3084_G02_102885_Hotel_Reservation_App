// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part C: fake hotel repository (no Firebase)

import 'package:hotel_reservation_app/hotel.dart';
import 'package:hotel_reservation_app/hotel_repository.dart';

/// Gives the map whatever stream the test wants: data, nothing or an error.
class FakeHotelRepository implements HotelRepository {
  FakeHotelRepository(this._stream);

  final Stream<List<Hotel>> _stream;

  @override
  Stream<List<Hotel>> watchHotels() => _stream;
}