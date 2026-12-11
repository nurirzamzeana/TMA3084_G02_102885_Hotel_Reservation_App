// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part B: read the phone's GPS position (Lesson 10, slide 26)

import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Why the location could not be read.
enum LocationFailure { serviceOff, denied, deniedForever, unavailable }

/// Error that the UI can show to the user as plain text.
class LocationException implements Exception {
  const LocationException(this.failure, this.message);

  final LocationFailure failure;
  final String message;

  @override
  String toString() => message;
}

class UserLocation {
  const UserLocation(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

/// The map only knows this abstract class, so tests can use a fake.
abstract class LocationService {
  Future<UserLocation> currentLocation();
}

class GeolocatorLocationService implements LocationService {
  @override
  Future<UserLocation> currentLocation() async {
    // 1. Is location turned on?
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw const LocationException(
        LocationFailure.serviceOff,
        'Location is turned off. Turn it on in the phone settings, '
        'then try again.',
      );
    }

    // 2. Did the user allow it? Ask for permission when needed.
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(
        LocationFailure.denied,
        'Location permission was denied. Allow it to find the nearest hotel.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        LocationFailure.deniedForever,
        'Location permission is blocked. Allow it in the app settings to '
        'find the nearest hotel.',
      );
    }

    // 3. Read the position.
    try {
      final position =
          await Geolocator.getCurrentPosition().timeout(
        const Duration(seconds: 20),
      );
      return UserLocation(position.latitude, position.longitude);
    } catch (_) {
      throw const LocationException(
        LocationFailure.unavailable,
        'Could not get your location. Please try again.',
      );
    }
  }
}