// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part C: fake services (no keys, no internet)

import 'dart:async';

import 'package:hotel_reservation_app/ai_service.dart';
import 'package:hotel_reservation_app/auth_service.dart';
import 'package:hotel_reservation_app/reservation_service.dart';

/// Fake AI. Give it an answer or an error. A gate holds the answer back
/// so a test can look at the loading state.
class FakeAiService implements AiService {
  FakeAiService({this.answer = '', this.error, this.gate});

  final String answer;
  final Object? error;
  final Completer<void>? gate;
  String? lastPrompt;

  @override
  Future<String> ask(String prompt) async {
    lastPrompt = prompt;
    if (gate != null) await gate!.future;
    if (error != null) throw error!;
    return answer;
  }
}

class FakeAuthService implements AuthService {
  FakeAuthService({this.error, this.gate});

  final Object? error;
  final Completer<void>? gate;
  String? lastEmail;
  String? lastPassword;

  @override
  Future<String> signUp({
    required String email,
    required String password,
  }) async {
    lastEmail = email;
    lastPassword = password;
    if (gate != null) await gate!.future;
    if (error != null) throw error!;
    return email;
  }
}

class FakeReservationService implements ReservationService {
  FakeReservationService({this.error});

  final Object? error;
  final List<Map<String, Object>> saved = [];

  @override
  Future<void> saveReservation({
    required String guestName,
    required String phone,
    required DateTime checkIn,
    required int guests,
    required String roomType,
    required bool breakfast,
  }) async {
    if (error != null) throw error!;
    saved.add({
      'guestName': guestName,
      'phone': phone,
      'checkIn': checkIn,
      'guests': guests,
      'roomType': roomType,
      'breakfast': breakfast,
    });
  }
}