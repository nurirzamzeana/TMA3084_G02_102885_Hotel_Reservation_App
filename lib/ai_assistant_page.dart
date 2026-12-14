
// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part A4: Concierge screen with four AI states

import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'app_theme.dart';
import 'firebase_ai_service.dart';

/// The four states of every AI request (Lesson 09, slide 47).
enum AiStatus { empty, loading, success, error }

class AiAssistantPage extends StatefulWidget {
  const AiAssistantPage({super.key, this.service});

  /// Tests pass a fake service here. The app uses Gemini when it is null.
  final AiService? service;

  @override
  State<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends State<AiAssistantPage> {
  static const _instruction =
      'You are a friendly hotel concierge. Answer in three short sentences '
      'or fewer.';

  final _prompt = TextEditingController();
  late final AiService _service = widget.service ?? FirebaseAiService();

  AiStatus _status = AiStatus.empty;
  String _answer = '';
  String _error = '';

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final question = _prompt.text.trim();
    if (question.isEmpty) {
      _fail('Please type a question first.');
      return;
    }
    setState(() => _status = AiStatus.loading);
    try {
      final a = await _service.ask('$_instruction\n\nQuestion: $question');
      if (!mounted) return;
      setState(() {
        _answer = a;
        _status = AiStatus.success;
      });
    } on AiException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Something went wrong.');
    }
  }

  void _clear() {
    setState(() {
      _prompt.clear();
      _answer = '';
      _error = '';
      _status = AiStatus.empty;
    });
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = AiStatus.error;
    });
  }

  Widget _centered(IconData icon, String text, {required Key key, Color? color}) {
    final tone = color ?? kMuted;
    return Column(
      key: key,
      children: [
        Icon(icon, color: tone, size: 40),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: tone, height: 1.4),
        ),
      ],
    );
  }

  // One switch draws the screen (Lesson 09, slide 48).
  Widget _body() => switch (_status) {
        AiStatus.empty => _centered(
            Icons.smart_toy_outlined,
            'Ask a question to begin.',
            key: const Key('ai_state_empty'),
          ),
        AiStatus.loading => const Column(
            key: Key('ai_state_loading'),
            children: [
              CircularProgressIndicator(color: kGold),
              SizedBox(height: 12),
              Text('Thinking...', style: TextStyle(color: kMuted)),
            ],
          ),
        AiStatus.success => Column(
            key: const Key('ai_state_success'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ANSWER', style: eyebrowStyle(color: kBrown)),
              const SizedBox(height: 10),
              Text(
                _answer,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: kCharcoal,
                ),
              ),
            ],
          ),
        AiStatus.error => _centered(
            Icons.error_outline,
            _error,
            color: kError,
            key: const Key('ai_state_error'),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final loading = _status == AiStatus.loading;
    final buttonText = switch (_status) {
      AiStatus.loading => 'Asking...',
      AiStatus.error => 'Try again',
      _ => 'Ask',
    };

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Ask the Concierge', style: serifStyle(size: 22)),
        centerTitle: true,
        backgroundColor: kIvory,
        foregroundColor: kCharcoal,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LuxCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    icon: Icons.auto_awesome_outlined,
                    title: 'CONCIERGE AI',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('ai_prompt'),
                    controller: _prompt,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Your question',
                      hintText: 'e.g. What can I do near a hotel in Kuching?',
                      labelStyle: const TextStyle(color: kMuted),
                      floatingLabelStyle: const TextStyle(color: kBrown),
                      filled: true,
                      fillColor: kIvory,
                      enabledBorder: border(kBorder),
                      focusedBorder: border(kGold, 1.6),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    key: const Key('ai_ask_button'),
                    onPressed: loading ? null : _ask,
                    style: FilledButton.styleFrom(
                      backgroundColor: kCharcoal,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: Icon(
                      _status == AiStatus.error ? Icons.refresh : Icons.send,
                      size: 20,
                    ),
                    label: Text(buttonText),
                  ),
                  TextButton.icon(
                    key: const Key('ai_clear_button'),
                    onPressed: loading ? null : _clear,
                    icon: const Icon(Icons.clear_all),
                    label: const Text('Clear'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LuxCard(
              padding: const EdgeInsets.all(24),
              child: SizedBox(width: double.infinity, child: _body()),
            ),
          ],
        ),
      ),
    );
  }
}
