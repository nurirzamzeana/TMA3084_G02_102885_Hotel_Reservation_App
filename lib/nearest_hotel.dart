// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part B: find the hotel closest to the user

import 'dart:math' as math;

import 'hotel.dart';

/// Straight-line distance in metres between two points (haversine formula).
double distanceMetres(double lat1, double lng1, double lat2, double lng2) {
  const earthRadius = 6371000.0;
  double rad(double degrees) => degrees * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final sinLat = math.sin(dLat / 2);
  final sinLng = math.sin(dLng / 2);
  final a = sinLat * sinLat +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * sinLng * sinLng;
  return 2 * earthRadius * math.asin(math.sqrt(a));
}

class NearestHotel {
  const NearestHotel(this.hotel, this.metres);

  final Hotel hotel;
  final double metres;
}

/// Returns null when there are no hotels.
NearestHotel? findNearestHotel(List<Hotel> hotels, double lat, double lng) {
  NearestHotel? best;
  for (final hotel in hotels) {
    final metres = distanceMetres(lat, lng, hotel.latitude, hotel.longitude);
    if (best == null || metres < best.metres) {
      best = NearestHotel(hotel, metres);
    }
  }
  return best;
}

/// "850 m" below one kilometre, otherwise "3.6 km".
String formatDistance(double metres) {
  final rounded = metres.round();
  if (rounded < 1000) return '$rounded m';
  return '${(metres / 1000).toStringAsFixed(1)} km';
}