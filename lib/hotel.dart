// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part B: a hotel read from Cloud Firestore

import 'package:free_map/free_map.dart' show LatLng;

class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.pricePerNight,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String city;
  final num pricePerNight;
  final double latitude;
  final double longitude;

  LatLng get position => LatLng(latitude, longitude);

  /// Text for the marker tooltip, for example
  /// "Aurelia Residences Samarahan" then "Kota Samarahan, RM 120 per night".
  String get label {
    final price = pricePerNight % 1 == 0
        ? pricePerNight.toInt().toString()
        : pricePerNight.toStringAsFixed(2);
    return '$name\n$city, RM $price per night';
  }

  /// Returns null when the document has no usable latitude and longitude.
  static Hotel? fromMap(String id, Map<String, dynamic> data) {
    final lat = data['latitude'];
    final lng = data['longitude'];
    if (lat is! num || lng is! num) return null;
    return Hotel(
      id: id,
      name: data['name'] as String? ?? 'Hotel',
      city: data['city'] as String? ?? '',
      pricePerNight: data['price_per_night'] as num? ?? 0,
      latitude: lat.toDouble(),
      longitude: lng.toDouble(),
    );
  }
}