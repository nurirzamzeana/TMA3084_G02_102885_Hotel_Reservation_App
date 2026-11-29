// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 06 Lesson 08

import 'package:material_ui/material_ui.dart';

// Luxury minimalist palette
const Color kIvory = Color(0xFFFAF6EF);
const Color kCream = Color(0xFFF3EBDD);
const Color kChampagne = Color(0xFFE8D8BC);
const Color kGold = Color(0xFFB08D57);
const Color kCharcoal = Color(0xFF2B2623);
const Color kBrown = Color(0xFF4A3B32);
const Color kMuted = Color(0xFF8A7F74);
const Color kBorder = Color(0xFFE6DCCB);
const Color kError = Color(0xFFB3261E);

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: kCharcoal,
    onPrimary: Colors.white,
    secondary: kGold,
    onSecondary: Colors.white,
    surface: kIvory,
    onSurface: kCharcoal,
    error: kError,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kIvory,
  );
}

// Serif style for headings.
TextStyle serifStyle({
  double size = 22,
  FontWeight weight = FontWeight.w600,
  Color color = kCharcoal,
}) {
  return TextStyle(
    fontFamily: 'serif',
    fontFamilyFallback: const ['Georgia', 'Times New Roman'],
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: 0.3,
    height: 1.2,
  );
}

// Small spaced capital labels.
TextStyle eyebrowStyle({Color color = kGold}) {
  return TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 2.2,
    color: color,
  );
}

// A soft white card with a thin border and a gentle shadow.
class LuxCard extends StatelessWidget {
  const LuxCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      // Material under the white background so ListTile paints correctly.
      child: Material(
        type: MaterialType.transparency,
        child: child,
      ),
    );
  }
}

// Icon and spaced capital title for a section.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: kGold),
        const SizedBox(width: 10),
        Text(title, style: eyebrowStyle(color: kBrown)),
      ],
    );
  }
}

// Fades and slides a child in. Items with a higher `order` start slightly
// later, so the screen appears one block after another.
class Reveal extends StatelessWidget {
  const Reveal({
    super.key,
    required this.animation,
    required this.order,
    required this.child,
  });

  final Animation<double> animation;
  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = (order * 0.1).clamp(0.0, 0.6);
    final timing = animation.drive(
      CurveTween(
        curve: Interval(start, start + 0.4, curve: Curves.easeOutCubic),
      ),
    );
    return FadeTransition(
      opacity: timing,
      child: SlideTransition(
        position: timing.drive(
          Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }
}