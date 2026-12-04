// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 07 Lesson 09 - Part A2: Sign-up screen (Firebase Authentication)

import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'auth_service.dart';

String? validateSignUpEmail(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Please enter your email.';
  final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!pattern.hasMatch(text)) return 'Please enter a valid email address.';
  return null;
}

String? validateSignUpPassword(String? value) {
  if (value == null || value.isEmpty) return 'Please enter a password.';
  if (value.length < 6) return 'Password must be at least 6 characters.';
  return null;
}

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key, this.authService});

  /// Tests pass a fake service here. The app uses Firebase when it is null.
  final AuthService? authService;

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  late final AuthService _auth = widget.authService ?? FirebaseAuthService();

  bool _loading = false;
  bool _hidePassword = true;
  String? _error;
  String? _createdEmail;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final email = await _auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      setState(() {
        _loading = false;
        _createdEmail = email;
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  InputDecoration _decoration(String label, IconData icon, {Widget? suffix}) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: kMuted),
      floatingLabelStyle: const TextStyle(color: kBrown),
      prefixIcon: Icon(icon, color: kGold),
      suffixIcon: suffix,
      filled: true,
      fillColor: kIvory,
      enabledBorder: border(kBorder),
      focusedBorder: border(kGold, 1.6),
      errorBorder: border(kError),
      focusedErrorBorder: border(kError, 1.6),
    );
  }

  @override
  Widget build(BuildContext context) {
    final createdEmail = _createdEmail;
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Account', style: serifStyle(size: 22)),
        centerTitle: true,
        backgroundColor: kIvory,
        foregroundColor: kCharcoal,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: LuxCard(
          child: createdEmail == null
              ? _buildForm()
              : _buildSuccess(createdEmail),
        ),
      ),
    );
  }

  // State 1 (form), state 2 (loading) and state 4 (error) live here.
  Widget _buildForm() {
    final error = _error;
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            icon: Icons.person_add_alt_1_outlined,
            title: 'NEW ACCOUNT',
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _decoration('Email', Icons.email_outlined),
            validator: validateSignUpEmail,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _hidePassword,
            decoration: _decoration(
              'Password',
              Icons.lock_outline,
              suffix: IconButton(
                tooltip: _hidePassword ? 'Show password' : 'Hide password',
                icon: Icon(
                  _hidePassword ? Icons.visibility_off : Icons.visibility,
                  color: kMuted,
                ),
                onPressed: () =>
                    setState(() => _hidePassword = !_hidePassword),
              ),
            ),
            validator: validateSignUpPassword,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmController,
            obscureText: _hidePassword,
            decoration: _decoration('Confirm password', Icons.lock_outline),
            validator: (String? value) {
              if (value != _passwordController.text) {
                return 'Passwords do not match.';
              }
              return null;
            },
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline, color: kError, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      error,
                      style: const TextStyle(color: kError, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _loading ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: kCharcoal,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Sign up'),
          ),
        ],
      ),
    );
  }

  // State 3 (success).
  Widget _buildSuccess(String email) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.check_circle_outline, color: kGold, size: 56),
        const SizedBox(height: 16),
        Text(
          'Account created',
          textAlign: TextAlign.center,
          style: serifStyle(size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          email,
          textAlign: TextAlign.center,
          style: const TextStyle(color: kMuted),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          style: FilledButton.styleFrom(
            backgroundColor: kCharcoal,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const Text('Back to booking'),
        ),
      ],
    );
  }
}