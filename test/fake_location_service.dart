// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part C: fake GPS (no phone, no permission dialog)

import 'dart:async';

import 'package:hotel_reservation_app/location_service.dart';

/// Gives the map a position or an error. A gate holds the answer back
/// so a test can look at the "locating" moment.
class FakeLocationService implements LocationService {
  FakeLocationService({this.location, this.error, this.gate});

  final UserLocation? location;
  final Object? error;
  final Completer<void>? gate;

  @override
  Future<UserLocation> currentLocation() async {
    if (gate != null) await gate!.future;
    if (error != null) throw error!;
    return location!;
  }
}