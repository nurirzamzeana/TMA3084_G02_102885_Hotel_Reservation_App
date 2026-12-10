// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 06 Lesson 08
// Lab 07: added Create account button in the AppBar (Part A2)
// Lab 07: saves the booking to Cloud Firestore when a service is given (Part A3)
// Lab 07: added Ask the concierge (Gemini) button in the AppBar (Part A4)
// Lab 08: added Hotel map button in the AppBar (Part B)

import 'package:material_ui/material_ui.dart';

import 'ai_assistant_page.dart';
import 'hotel_map_page.dart';
import 'hotel_repository.dart';
import 'app_theme.dart';
import 'reservation_service.dart';
import 'room_list_page.dart';
import 'room_type.dart';
import 'sign_up_page.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, this.reservationService});

  /// When null (for example in tests) the booking is not saved to Firestore.
  final ReservationService? reservationService;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  // Animation 1: controller for the staggered fade and slide-in.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  bool _saving = false;
  String? _dateError;
  String? _policyError;

  @override
  void initState() {
    super.initState();
    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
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

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final selectedDate = _checkIn!;
    final checkInText =
        MaterialLocalizations.of(context).formatShortDate(selectedDate);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    // Part A3: save to Firestore first. Without a service (tests) this is
    // skipped, so the old behaviour stays exactly the same.
    final service = widget.reservationService;
    if (service != null) {
      setState(() => _saving = true);
      try {
        await service.saveReservation(
          guestName: guest,
          phone: _phoneController.text.trim(),
          checkIn: selectedDate,
          guests: _guests.round(),
          roomType: _room.name,
          breakfast: _breakfast,
        );
      } on ReservationException catch (e) {
        if (!mounted) return;
        setState(() => _saving = false);
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: kError,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            content: Text(
              e.message,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
        return;
      }
      if (!mounted) return;
      setState(() => _saving = false);
    }

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: kCharcoal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          'Booking saved for $guest',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );

    // Smooth fade transition to the next screen.
    navigator.push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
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
    final checkIn = _checkIn;
    final dateError = _dateError;
    final policyError = _policyError;
    const errorStyle = TextStyle(color: kError, fontSize: 12);

    return Scaffold(
      appBar: AppBar(
        title: Text('Book a Room', style: serifStyle(size: 22)),
        centerTitle: true,
        backgroundColor: kIvory,
        foregroundColor: kCharcoal,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            tooltip: 'Hotel map',
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => HotelMapPage(hotelRepository: FirebaseHotelRepository())),
            ),
          ),
          IconButton(
            tooltip: 'Ask the concierge',
            icon: const Icon(Icons.auto_awesome_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const AiAssistantPage()),
            ),
          ),
          IconButton(
            tooltip: 'Create account',
            icon: const Icon(Icons.person_add_alt_1_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SignUpPage()),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Reveal(
                animation: _intro,
                order: 0,
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [kCharcoal, kBrown],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Stack(
                    children: [
                      const Positioned(
                        right: -12,
                        bottom: -16,
                        child: Icon(
                          Icons.villa_outlined,
                          size: 120,
                          color: Color(0x26E8D8BC),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('AURELIA RESIDENCES', style: eyebrowStyle()),
                            const SizedBox(height: 14),
                            Text(
                              'Your stay,\nbeautifully arranged',
                              style: serifStyle(size: 28, color: Colors.white),
                            ),
                            const SizedBox(height: 16),
                            Container(width: 44, height: 2, color: kGold),
                            const SizedBox(height: 14),
                            const Text(
                              'Share a few details and we will prepare your room.',
                              style: TextStyle(
                                color: Color(0xCCFAF6EF),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Reveal(
                animation: _intro,
                order: 1,
                child: LuxCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(
                        icon: Icons.person_outline,
                        title: 'GUEST DETAILS',
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        decoration: _decoration('Guest name', Icons.person_outline),
                        validator: validateName,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: _decoration('Phone number', Icons.phone_outlined),
                        validator: validatePhone,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Reveal(
                animation: _intro,
                order: 2,
                child: LuxCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(
                        icon: Icons.event_outlined,
                        title: 'STAY DETAILS',
                      ),
                      const SizedBox(height: 16),
                      Material(
                        color: kIvory,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: kBorder),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _pickDate,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_month_outlined,
                                  color: kGold,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    checkIn == null
                                        ? 'Choose check-in date'
                                        : MaterialLocalizations.of(context)
                                            .formatShortDate(checkIn),
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: checkIn == null
                                          ? kMuted
                                          : kCharcoal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (dateError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 12),
                          child: Text(dateError, style: errorStyle),
                        ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Text('GUESTS', style: eyebrowStyle(color: kBrown)),
                          const Spacer(),
                          Text(
                            '${_guests.round()}',
                            style: serifStyle(size: 22),
                          ),
                        ],
                      ),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: kGold,
                          inactiveTrackColor: kChampagne,
                          thumbColor: kCharcoal,
                          valueIndicatorColor: kCharcoal,
                          trackHeight: 3,
                          tickMarkShape: SliderTickMarkShape.noTickMark,
                        ),
                        child: Slider(
                          value: _guests,
                          min: 1,
                          max: 6,
                          divisions: 5,
                          label: _guests.round().toString(),
                          onChanged: (double value) =>
                              setState(() => _guests = value),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<RoomPreference>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: kCharcoal,
                          selectedBackgroundColor: kCharcoal,
                          selectedForegroundColor: Colors.white,
                          side: const BorderSide(color: kBorder),
                        ),
                        segments: const [
                          ButtonSegment(
                            value: RoomPreference.single,
                            label: Text('Single'),
                          ),
                          ButtonSegment(
                            value: RoomPreference.double,
                            label: Text('Double'),
                          ),
                          ButtonSegment(
                            value: RoomPreference.family,
                            label: Text('Family'),
                          ),
                        ],
                        selected: {_room},
                        onSelectionChanged: (Set<RoomPreference> next) =>
                            setState(() => _room = next.first),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Reveal(
                animation: _intro,
                order: 3,
                child: LuxCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(
                        icon: Icons.tune,
                        title: 'PREFERENCES',
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Include breakfast'),
                        value: _breakfast,
                        onChanged: (bool value) =>
                            setState(() => _breakfast = value),
                      ),
                      const Divider(color: kBorder, height: 1),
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Reveal(
                animation: _intro,
                order: 4,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: kCharcoal,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.arrow_forward, size: 20),
                  label: const Text('Reserve'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}