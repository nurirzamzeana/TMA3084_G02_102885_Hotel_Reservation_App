// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 06 Lesson 08

import 'package:material_ui/material_ui.dart';

const Color kTeal = Color(0xFF0B6E6E);
const Color kTealLight = Color(0xFF2FA39A);
const Color kTealPale = Color(0xFFD7EEEB);
const Color kGold = Color(0xFFD99A2B);
const Color kCream = Color(0xFFF4F8F7);

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: kTeal);
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: kCream,
    appBarTheme: const AppBarTheme(
      backgroundColor: kTeal,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
    ),
  );
}