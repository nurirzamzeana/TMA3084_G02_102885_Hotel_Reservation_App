// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part A4: One contract for every AI service

/// The screen depends on this class only. In the app it gets the real
/// service. In tests it gets a fake.
abstract class AiService {
  Future<String> ask(String prompt);
}

/// A message the screen can show to the user.
class AiException implements Exception {
  AiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The special case for too many calls.
class RateLimitException extends AiException {
  RateLimitException() : super('Too many requests. Wait and try again.');
}