
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:your_app/booking_form_page.dart';

void main() {
  group('REQ-12: Booking Form Validation', () {
    testWidgets(
      'AC1: Empty fields show validation errors',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: BookingFormPage(),
          ),
        );

        await tester.tap(find.text('Reserve'));
        await tester.pumpAndSettle();

        expect(find.text('Name is required'), findsOneWidget);
        expect(find.text('Phone number is required'), findsOneWidget);
        expect(find.text('Please select a check-in date'), findsOneWidget);
        expect(find.text('Please accept the policy'), findsOneWidget);
      },
    );

    testWidgets(
      'AC2: Phone number with fewer than 10 digits shows an error',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: BookingFormPage(),
          ),
        );

        await tester.enterText(
          find.byType(TextFormField).at(1),
          '123456789',
        );

        await tester.tap(find.text('Reserve'));
        await tester.pumpAndSettle();

        expect(
          find.text('Use 10 or 11 digits, numbers only'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'AC3: Name with fewer than 3 characters shows an error',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: BookingFormPage(),
          ),
        );

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'Al',
        );

        await tester.tap(find.text('Reserve'));
        await tester.pumpAndSettle();

        expect(
          find.text('Name must have at least 3 characters'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'AC4: Valid booking details open Choose Your Room screen',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: BookingFormPage(),
          ),
        );

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'Nana',
        );

        await tester.enterText(
          find.byType(TextFormField).at(1),
          '0123456789',
        );

        // Select a valid check-in date.
        await tester.tap(find.text('Check-in Date'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('15').last);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        // Accept the policy.
        await tester.tap(find.byType(Checkbox));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Reserve'));
        await tester.pumpAndSettle();

        expect(find.text('Choose Your Room'), findsOneWidget);
      },
    );

    testWidgets(
      'AC5: Typing a valid name removes the name error',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: BookingFormPage(),
          ),
        );

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'Al',
        );

        await tester.tap(find.text('Reserve'));
        await tester.pumpAndSettle();

        expect(
          find.text('Name must have at least 3 characters'),
          findsOneWidget,
        );

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'Alice',
        );

        await tester.pumpAndSettle();

        expect(
          find.text('Name must have at least 3 characters'),
          findsNothing,
        );
      },
    );
  });
}
