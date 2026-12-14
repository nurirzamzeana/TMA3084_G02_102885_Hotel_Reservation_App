
// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part C: tests for the four AI states

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_assistant_page.dart';
import 'package:hotel_reservation_app/ai_service.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Future<void> pumpPage(WidgetTester t, AiService service) async {
  await t.pumpWidget(MaterialApp(home: AiAssistantPage(service: service)));
}

Future<void> ask(WidgetTester t, String question) async {
  await t.enterText(find.byKey(const Key('ai_prompt')), question);
  await t.tap(find.byKey(const Key('ai_ask_button')));
}

void main() {
  group('TMA3084 G02 102885 - AI concierge screen', () {
    testWidgets('starts in the empty state', (t) async {
      await pumpPage(t, FakeAiService());
      expect(find.byKey(const Key('ai_state_empty')), findsOneWidget);
      expect(find.text('Ask a question to begin.'), findsOneWidget);
    });

    testWidgets('shows the answer in the success state', (t) async {
      final fake = FakeAiService(answer: 'Visit the waterfront.');
      await pumpPage(t, fake);
      await ask(t, 'What can I do in Kuching?');
      await t.pumpAndSettle();
      expect(find.byKey(const Key('ai_state_success')), findsOneWidget);
      expect(find.text('Visit the waterfront.'), findsOneWidget);
      expect(fake.lastPrompt, contains('What can I do in Kuching?'));
    });

    testWidgets('clears the question and returns to the empty state',
        (t) async {
      await pumpPage(t, FakeAiService(answer: 'Visit the waterfront.'));
      await ask(t, 'What can I do in Kuching?');
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('ai_clear_button')));
      await t.pumpAndSettle();

      expect(find.byKey(const Key('ai_state_empty')), findsOneWidget);
      expect(find.byKey(const Key('ai_prompt')), findsOneWidget);
      expect(
        t.widget<TextField>(
          find.byKey(const Key('ai_prompt')),
        ).controller!.text,
        isEmpty,
      );
    });

    testWidgets('shows loading and locks the button while waiting',
        (t) async {
      final gate = Completer<void>();
      await pumpPage(t, FakeAiService(answer: 'Done', gate: gate));
      await ask(t, 'Hello');
      await t.pump();
      expect(find.byKey(const Key('ai_state_loading')), findsOneWidget);
      expect(find.text('Asking...'), findsOneWidget);
      final button = t.widget<FilledButton>(
        find.byKey(const Key('ai_ask_button')),
      );
      expect(button.onPressed, isNull);

      gate.complete();
      await t.pumpAndSettle();
      expect(find.byKey(const Key('ai_state_success')), findsOneWidget);
    });

    testWidgets('shows the message of an AiException', (t) async {
      await pumpPage(t, FakeAiService(error: AiException('Boom')));
      await ask(t, 'Hello');
      await t.pumpAndSettle();
      expect(find.byKey(const Key('ai_state_error')), findsOneWidget);
      expect(find.text('Boom'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('shows the rate limit message', (t) async {
      await pumpPage(t, FakeAiService(error: RateLimitException()));
      await ask(t, 'Hello');
      await t.pumpAndSettle();
      expect(find.text('Too many requests. Wait and try again.'),
          findsOneWidget);
    });

    testWidgets('shows a generic message for unknown errors', (t) async {
      await pumpPage(t, FakeAiService(error: Exception('network down')));
      await ask(t, 'Hello');
      await t.pumpAndSettle();
      expect(find.text('Something went wrong.'), findsOneWidget);
    });

    testWidgets('asks for a question when the box is empty', (t) async {
      final fake = FakeAiService(answer: 'Never used');
      await pumpPage(t, fake);
      await t.tap(find.byKey(const Key('ai_ask_button')));
      await t.pumpAndSettle();
      expect(find.text('Please type a question first.'), findsOneWidget);
      expect(fake.lastPrompt, isNull);
    });
  });
}
