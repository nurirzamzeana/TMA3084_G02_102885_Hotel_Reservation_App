// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 - Part C: Integration test (TMA3084 G02 102885)

import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_assistant_page.dart';
import 'package:hotel_reservation_app/app_theme.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/hotel.dart';
import 'package:hotel_reservation_app/hotel_map_page.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/fake_hotel_repository.dart';
import '../test/fake_location_service.dart';
import '../test/fakes.dart';

Widget _wrap(Widget child) =>
    MaterialApp(theme: buildAppTheme(), home: child);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('TMA3084 G02 102885 booking form shows the app bar buttons',
      (tester) async {
    await tester.pumpWidget(
      _wrap(BookingFormPage(reservationService: FakeReservationService())),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.map_outlined), findsOneWidget);
  });

  testWidgets('TMA3084 G02 102885 user asks the concierge and sees an answer',
      (tester) async {
    await tester.pumpWidget(_wrap(AiAssistantPage(service: FakeAiService())));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('ai_state_empty')), findsOneWidget);

    await tester.enterText(
        find.byKey(const ValueKey('ai_prompt')), 'Best time to visit Kuching?');
    await tester.tap(find.byKey(const ValueKey('ai_ask_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('ai_state_success')), findsOneWidget);
  });

  testWidgets('TMA3084 G02 102885 user taps Locate me and sees a location note',
      (tester) async {
    await tester.pumpWidget(_wrap(HotelMapPage(
      hotelRepository: FakeHotelRepository(
        Stream<List<Hotel>>.value(const <Hotel>[]),
      ),
      locationService: FakeLocationService(),
    )));
    // The map loads tiles from the network, so pump a fixed time, not settle.
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(find.byTooltip('Locate me'));
    await tester.pump(const Duration(seconds: 2));

    expect(find.byKey(const ValueKey('location_note')), findsOneWidget);
  });
}