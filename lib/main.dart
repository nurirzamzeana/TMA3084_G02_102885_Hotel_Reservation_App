// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 06 Lesson 08

import 'package:material_ui/material_ui.dart';

import 'booking_form_page.dart';

void main() => runApp(const HotelReservationApp());

class HotelReservationApp extends StatelessWidget {
  const HotelReservationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: const BookingFormPage(),
    );
  }
}