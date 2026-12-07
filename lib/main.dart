// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part A1: Firebase initialisation
// Part A3: booking page now receives the Firestore reservation service
// Part A4: App Check (debug provider) for Firebase AI Logic

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'booking_form_page.dart';
import 'firebase_options.dart';
import 'reservation_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Debug providers are for development only (Lesson 09, slide 43).
  // firebase_app_check 0.5.x renamed the slide's androidProvider and
  // appleProvider parameters to providerAndroid and providerApple.
  await FirebaseAppCheck.instance.activate(
    providerAndroid: const AndroidDebugProvider(),
    providerApple: const AppleDebugProvider(),
  );
  // Evidence for Part A1: prints the Project ID only, never any key.
  debugPrint(
    'TMA3084 G02 102885 - Firebase ready, Project ID: '
    '${Firebase.app().options.projectId}',
  );
  runApp(const HotelReservationApp());
}

class HotelReservationApp extends StatelessWidget {
  const HotelReservationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation',
      theme: buildAppTheme(),
      home: BookingFormPage(reservationService: FirebaseReservationService()),
    );
  }
}