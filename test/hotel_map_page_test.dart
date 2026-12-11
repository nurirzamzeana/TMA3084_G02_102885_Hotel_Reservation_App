// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part C: tests for the map, hotel markers and Locate me

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:free_map/free_map.dart';
import 'package:hotel_reservation_app/hotel.dart';
import 'package:hotel_reservation_app/hotel_map_page.dart';
import 'package:hotel_reservation_app/hotel_repository.dart';
import 'package:hotel_reservation_app/location_service.dart';
import 'package:hotel_reservation_app/map_config.dart';
import 'package:hotel_reservation_app/nearest_hotel.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_hotel_repository.dart';
import 'fake_location_service.dart';

// Both hotels are a few hundred metres from FCSIT, so they are on screen.
const _hotels = [
  Hotel(
    id: '1',
    name: 'Aurelia Residences Samarahan',
    city: 'Kota Samarahan',
    pricePerNight: 120,
    latitude: 1.4700,
    longitude: 110.4300,
  ),
  Hotel(
    id: '2',
    name: 'Aurelia Residences Kuching',
    city: 'Kuching',
    pricePerNight: 140.5,
    latitude: 1.4660,
    longitude: 110.4280,
  ),
];

Future<MapController> pumpMap(
  WidgetTester t, {
  String mapKey = 'test-key',
  HotelRepository? hotels,
  LocationService? location,
}) async {
  final controller = MapController();
  await t.pumpWidget(
    MaterialApp(
      home: HotelMapPage(
        mapController: controller,
        tiles: const SizedBox.shrink(),
        mapKey: mapKey,
        hotelRepository: hotels,
        locationService: location,
      ),
    ),
  );
  await t.pump();
  await t.pump();
  return controller;
}

void main() {
  group('TMA3084 G02 102885 - hotel map screen', () {
    testWidgets('is centred on FCSIT', (t) async {
      await pumpMap(t);
      final map = t.widget<FlutterMap>(find.byType(FlutterMap));
      expect(map.options.initialCenter, kFcsit);
      expect(map.options.initialZoom, 15.0);
    });

    testWidgets('has buttons with tooltips', (t) async {
      await pumpMap(t);
      expect(find.byTooltip('Go to FCSIT'), findsOneWidget);
      expect(find.byTooltip('Locate me'), findsOneWidget);
      expect(find.byTooltip('Zoom in'), findsOneWidget);
      expect(find.byTooltip('Zoom out'), findsOneWidget);
      expect(find.byTooltip('FCSIT, UNIMAS'), findsOneWidget);
    });

    testWidgets('zoom in and zoom out change the zoom by one', (t) async {
      final controller = await pumpMap(t);
      final start = controller.camera.zoom;
      await t.tap(find.byTooltip('Zoom in'));
      await t.pump();
      expect(controller.camera.zoom, start + 1.0);
      await t.tap(find.byTooltip('Zoom out'));
      await t.pump();
      expect(controller.camera.zoom, start);
    });

    testWidgets('Go to FCSIT brings the map back to the campus', (t) async {
      final controller = await pumpMap(t);
      controller.move(const LatLng(1.5, 110.3), 12.0);
      await t.pump();
      await t.tap(find.byTooltip('Go to FCSIT'));
      await t.pump();
      expect(controller.camera.center.latitude, closeTo(kFcsit.latitude, 1e-6));
      expect(
        controller.camera.center.longitude,
        closeTo(kFcsit.longitude, 1e-6),
      );
      expect(controller.camera.zoom, 15.0);
    });

    testWidgets('warns when the map key is missing', (t) async {
      await pumpMap(t, mapKey: '');
      expect(find.byKey(const Key('map_key_missing')), findsOneWidget);
    });

    testWidgets('shows no warning when a key is given', (t) async {
      await pumpMap(t);
      expect(find.byKey(const Key('map_key_missing')), findsNothing);
    });
  });

  group('TMA3084 G02 102885 - hotel markers', () {
    testWidgets('shows no hotel status without a repository', (t) async {
      await pumpMap(t);
      expect(find.byKey(const Key('hotel_status')), findsNothing);
    });

    testWidgets('shows a marker with a tooltip for every hotel', (t) async {
      await pumpMap(t, hotels: FakeHotelRepository(Stream.value(_hotels)));
      expect(find.byIcon(Icons.hotel), findsNWidgets(2));
      expect(find.byTooltip(_hotels[0].label), findsOneWidget);
      expect(find.byTooltip(_hotels[1].label), findsOneWidget);
      expect(find.text('2 hotels'), findsOneWidget);
    });

    testWidgets('says "1 hotel" for a single hotel', (t) async {
      await pumpMap(
        t,
        hotels: FakeHotelRepository(Stream.value([_hotels.first])),
      );
      expect(find.text('1 hotel'), findsOneWidget);
    });

    testWidgets('shows loading before the first snapshot', (t) async {
      final controller = StreamController<List<Hotel>>();
      addTearDown(controller.close);
      await pumpMap(t, hotels: FakeHotelRepository(controller.stream));
      expect(find.text('Loading hotels...'), findsOneWidget);
    });

    testWidgets('shows the message of a HotelException', (t) async {
      await pumpMap(
        t,
        hotels: FakeHotelRepository(
          Stream<List<Hotel>>.error(const HotelException('No hotels today')),
        ),
      );
      expect(find.text('No hotels today'), findsOneWidget);
    });

    testWidgets('shows a generic message for other errors', (t) async {
      await pumpMap(
        t,
        hotels: FakeHotelRepository(
          Stream<List<Hotel>>.error(Exception('network down')),
        ),
      );
      expect(find.text('Could not load the hotels.'), findsOneWidget);
    });

    testWidgets('tapping a marker shows the hotel details', (t) async {
      await pumpMap(t, hotels: FakeHotelRepository(Stream.value(_hotels)));
      await t.tap(find.byTooltip(_hotels[0].label));
      await t.pump();
      expect(find.text(_hotels[0].label), findsOneWidget);
    });
  });

  group('TMA3084 G02 102885 - Locate me', () {
    const here = UserLocation(1.4665, 110.4281);

    testWidgets('moves the map and shows the nearest hotel', (t) async {
      final controller = await pumpMap(
        t,
        hotels: FakeHotelRepository(Stream.value(_hotels)),
        location: FakeLocationService(location: here),
      );
      await t.tap(find.byTooltip('Locate me'));
      await t.pumpAndSettle();

      final metres = distanceMetres(
        here.latitude,
        here.longitude,
        _hotels[1].latitude,
        _hotels[1].longitude,
      );
      expect(
        find.text(
          'Nearest hotel: Aurelia Residences Kuching, '
          '${formatDistance(metres)} away',
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.person_pin_circle), findsOneWidget);
      expect(controller.camera.zoom, 14.0);
      expect(controller.camera.center.latitude, closeTo(here.latitude, 1e-6));
    });

    testWidgets('says so when there are no hotels to compare', (t) async {
      await pumpMap(t, location: FakeLocationService(location: here));
      await t.tap(find.byTooltip('Locate me'));
      await t.pumpAndSettle();
      expect(find.text('No hotels to compare yet.'), findsOneWidget);
    });

    testWidgets('shows the permission denied message', (t) async {
      await pumpMap(
        t,
        hotels: FakeHotelRepository(Stream.value(_hotels)),
        location: FakeLocationService(
          error: const LocationException(
            LocationFailure.denied,
            'Location permission was denied. Allow it to find the nearest '
            'hotel.',
          ),
        ),
      );
      await t.tap(find.byTooltip('Locate me'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('location_note')), findsOneWidget);
      expect(
        find.text(
          'Location permission was denied. Allow it to find the nearest '
          'hotel.',
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.person_pin_circle), findsNothing);
    });

    testWidgets('shows the message when location is turned off', (t) async {
      await pumpMap(
        t,
        location: FakeLocationService(
          error: const LocationException(
            LocationFailure.serviceOff,
            'Location is turned off. Turn it on in the phone settings, '
            'then try again.',
          ),
        ),
      );
      await t.tap(find.byTooltip('Locate me'));
      await t.pumpAndSettle();
      expect(
        find.text(
          'Location is turned off. Turn it on in the phone settings, '
          'then try again.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows a generic message for unknown errors', (t) async {
      await pumpMap(
        t,
        location: FakeLocationService(error: Exception('gps broke')),
      );
      await t.tap(find.byTooltip('Locate me'));
      await t.pumpAndSettle();
      expect(
        find.text('Could not get your location. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('locks the button while the position is being read',
        (t) async {
      final gate = Completer<void>();
      await pumpMap(
        t,
        hotels: FakeHotelRepository(Stream.value(_hotels)),
        location: FakeLocationService(location: here, gate: gate),
      );
      await t.tap(find.byTooltip('Locate me'));
      await t.pump();
      final button = t.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.my_location),
      );
      expect(button.onPressed, isNull);

      gate.complete();
      await t.pumpAndSettle();
      expect(find.byKey(const Key('location_note')), findsOneWidget);
    });
  });
}