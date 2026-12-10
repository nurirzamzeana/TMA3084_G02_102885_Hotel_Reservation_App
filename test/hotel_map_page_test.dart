// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part C: tests for the map screen (no network)

import 'package:flutter_test/flutter_test.dart';
import 'package:free_map/free_map.dart';
import 'package:hotel_reservation_app/hotel_map_page.dart';
import 'package:hotel_reservation_app/map_config.dart';
import 'package:material_ui/material_ui.dart';

Future<MapController> pumpMap(
  WidgetTester t, {
  String mapKey = 'test-key',
}) async {
  final controller = MapController();
  await t.pumpWidget(
    MaterialApp(
      home: HotelMapPage(
        mapController: controller,
        tiles: const SizedBox.shrink(),
        mapKey: mapKey,
      ),
    ),
  );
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
}