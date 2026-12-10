// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part B: map settings (no key is stored in this file)

import 'package:free_map/free_map.dart' show LatLng;

/// Read at run time from env.json with --dart-define-from-file=env.json.
/// The real key never appears in the code or in Git.
const String kMapTilerKey = String.fromEnvironment('MAPTILER_KEY');

/// FCSIT, UNIMAS (Lesson 10, slide 41).
const LatLng kFcsit = LatLng(1.46829, 110.42905);