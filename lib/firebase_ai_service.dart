// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part A4: Firebase AI Logic (Gemini Developer API)
// No API key is used anywhere in this app. Firebase AI Logic handles access.

import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import 'ai_service.dart';

/// Lighter stable model from the Firebase docs (the slide uses
/// gemini-3.8-flash). Change only this line to switch models.
const String kGeminiModel = 'gemini-3.5-flash-lite';

/// The slide requires 20 seconds. Raise it only to test, then put it back.
const Duration kAskTimeout = Duration(seconds: 20);

class FirebaseAiService implements AiService {
  // Created on first use, so building this object never needs Firebase.
  late final _model =
      FirebaseAI.googleAI().generativeModel(model: kGeminiModel);

  @override
  Future<String> ask(String prompt) async {
    final watch = Stopwatch()..start();
    debugPrint('[FirebaseAiService] ask started, model $kGeminiModel');
    try {
      final r = await _model
          .generateContent([Content.text(prompt)])
          .timeout(kAskTimeout);
      final text = r.text?.trim() ?? '';
      debugPrint('[FirebaseAiService] answer after '
          '${watch.elapsedMilliseconds} ms');
      if (text.isEmpty) {
        throw AiException('The AI gave no answer. Please try again.');
      }
      return text;
    } on AiException {
      rethrow;
    } on TimeoutException {
      debugPrint('[FirebaseAiService] timeout after '
          '${watch.elapsedMilliseconds} ms');
      throw AiException('The AI took too long. Try again.');
    } on QuotaExceeded {
      throw RateLimitException();
    } on FirebaseAIException catch (e) {
      debugPrint('[FirebaseAiService] FirebaseAIException: ${e.message}');
      throw AiException(e.message);
    } catch (e) {
      debugPrint('[FirebaseAiService] ${e.runtimeType}: $e');
      throw AiException('Could not get an answer (${e.runtimeType}): $e');
    }
  }
}