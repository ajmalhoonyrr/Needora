import 'material.dart';

/// Needora palette, taken from the Figma design system page and the
/// UI/UX spec (section 2.1).
class AppColors {
  AppColors._();

  static const navy = Color(0xFF011C3C);
  static const navyDeep = Color(0xFF00122A);
  static const blue = Color(0xFF006DFC);
  static const teal = Color(0xFF017CB6);
  static const green = Color(0xFF019762);
  static const sparkGreen = Color(0xFF1FBE6C);
  static const success = Color(0xFF067647);
  static const error = Color(0xFFD92D20);
  static const warning = Color(0xFFB54708);
  static const orange = Color(0xFFF79009);

  static const white = Color(0xFFFFFFFF);
  static const canvas = Color(0xFFF6F8FB);
  static const border = Color(0xFFE2E8F0);
  static const slate = Color(0xFF425466);
  static const muted = Color(0xFF8193A8);
  static const field = Color(0xFFF4F7FB);

  static const blueTint = Color(0xFFEAF2FF);
  static const tealTint = Color(0xFFE3F3FA);
  static const greenTint = Color(0xFFE5F5EC);
  static const errorTint = Color(0xFFFDECEA);
  static const warningTint = Color(0xFFFEF4E4);
  static const slateTint = Color(0xFFEEF2F6);

  // Blue button gradient (left to right) used for every primary CTA.
  static const actionGradient = LinearGradient(
    colors: [Color(0xFF0066FF), Color(0xFF1492DC)],
  );
  static const dangerGradient = LinearGradient(
    colors: [Color(0xFFD92D20), Color(0xFFF76B6B)],
  );
  static const successGradient = LinearGradient(
    colors: [Color(0xFF079455), Color(0xFF22C55E)],
  );

  // Navy card used on the Pro side for big numbers (earnings, trust score).
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B2B55), Color(0xFF0A4FD6), Color(0xFF006DFC)],
  );

  // Soft blue-to-mint fill behind amount panels on the customer side.
  static const amountGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE9F1FF), Color(0xFFEAF7F1)],
  );
}

/// Colour tone for icon tiles, chips and banners.
enum Tone { blue, green, orange, teal, red, navy, slate }

extension ToneColors on Tone {
  Color get color {
    switch (this) {
      case Tone.blue:
        return AppColors.blue;
      case Tone.green:
        return AppColors.green;
      case Tone.orange:
        return AppColors.orange;
      case Tone.teal:
        return AppColors.teal;
      case Tone.red:
        return AppColors.error;
      case Tone.navy:
        return AppColors.navy;
      case Tone.slate:
        return AppColors.slate;
    }
  }

  Color get tint {
    switch (this) {
      case Tone.blue:
        return AppColors.blueTint;
      case Tone.green:
        return AppColors.greenTint;
      case Tone.orange:
        return AppColors.warningTint;
      case Tone.teal:
        return AppColors.tealTint;
      case Tone.red:
        return AppColors.errorTint;
      case Tone.navy:
        return AppColors.slateTint;
      case Tone.slate:
        return AppColors.slateTint;
    }
  }

  /// Text colour used on a tinted background (banners, status pills).
  Color get onTint {
    switch (this) {
      case Tone.green:
        return AppColors.success;
      case Tone.orange:
        return AppColors.warning;
      default:
        return color;
    }
  }

  LinearGradient get gradient {
    switch (this) {
      case Tone.blue:
        return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3B8CFF), Color(0xFF0060E6)]);
      case Tone.green:
        return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF22C55E), Color(0xFF019762)]);
      case Tone.orange:
        return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFDB022), Color(0xFFF08C00)]);
      case Tone.teal:
        return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2BAEE6), Color(0xFF017CB6)]);
      case Tone.red:
        return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF7A70), Color(0xFFE5484D)]);
      case Tone.navy:
      case Tone.slate:
        return const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B2B55), Color(0xFF011C3C)]);
    }
  }
}
