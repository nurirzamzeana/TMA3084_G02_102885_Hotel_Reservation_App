// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 06 Lesson 08

import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  void _submit() {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final checkInText =
        MaterialLocalizations.of(context).formatShortDate(_checkIn!);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Booking saved for $guest'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: kTealPale),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: kTeal,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final checkIn = _checkIn;
    final dateError = _dateError;
    final policyError = _policyError;
    final errorStyle = TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontSize: 12,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Book a Room')),
      // Animation 1: the whole screen fades in and slides up when it opens.
      body: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, t, child) {
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 30 * (1 - t)),
              child: child,
            ),
          );
        },
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [kTeal, kTealLight],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.hotel, color: Colors.white, size: 40),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Plan your stay',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Fill in your details to book a room.',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _section('Guest details', [
                  TextFormField(
                    controller: _nameController,
                    decoration: _decoration('Guest name', Icons.person),
                    validator: validateName,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _decoration('Phone number', Icons.phone),
                    validator: validatePhone,
                  ),
                ]),
                const SizedBox(height: 16),
                _section('Stay details', [
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      checkIn == null
                          ? 'Choose check-in date'
                          : MaterialLocalizations.of(context)
                              .formatShortDate(checkIn),
                    ),
                  ),
                  if (dateError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 12),
                      child: Text(dateError, style: errorStyle),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    'Guests: ${_guests.round()}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Slider(
                    value: _guests,
                    min: 1,
                    max: 6,
                    divisions: 5,
                    label: _guests.round().toString(),
                    onChanged: (double value) =>
                        setState(() => _guests = value),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<RoomPreference>(
                    segments: const [
                      ButtonSegment(
                        value: RoomPreference.single,
                        label: Text('Single'),
                        icon: Icon(Icons.single_bed),
                      ),
                      ButtonSegment(
                        value: RoomPreference.double,
                        label: Text('Double'),
                        icon: Icon(Icons.bed),
                      ),
                      ButtonSegment(
                        value: RoomPreference.family,
                        label: Text('Family'),
                        icon: Icon(Icons.family_restroom),
                      ),
                    ],
                    selected: {_room},
                    onSelectionChanged: (Set<RoomPreference> next) =>
                        setState(() => _room = next.first),
                  ),
                ]),
                const SizedBox(height: 16),
                _section('Preferences', [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Include breakfast'),
                    value: _breakfast,
                    onChanged: (bool value) =>
                        setState(() => _breakfast = value),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('I accept the hotel policy'),
                    value: _accepted,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (bool? value) {
                      setState(() {
                        _accepted = value ?? false;
                        _policyError = null;
                      });
                    },
                  ),
                  if (policyError != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(policyError, style: errorStyle),
                    ),
                ]),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Reserve'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}