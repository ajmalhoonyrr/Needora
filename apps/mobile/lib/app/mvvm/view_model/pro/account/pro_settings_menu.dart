import 'package:get/get.dart';

import '../../../../config/app_colors.dart';
import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/session_repository.dart';
import '../../../view/pro/account/widgets/settings_sheet.dart';

/// Settings list opened from "Open settings" on P-23, plus the language sheet.
class ProSettingsMenu {
  ProSettingsMenu._();

  static const _items = [
    SettingsItem('Notification settings', Icons.notifications_none_rounded),
    SettingsItem('Account & security', Icons.lock_outline_rounded),
    SettingsItem('Payout method', Icons.account_balance_wallet_outlined, tone: Tone.green),
    SettingsItem('Availability', Icons.event_available_outlined),
    SettingsItem('Service coverage', Icons.place_outlined, tone: Tone.teal),
    SettingsItem('Documents', Icons.description_outlined, tone: Tone.orange),
    SettingsItem('Language', Icons.translate_rounded, tone: Tone.teal),
    SettingsItem('Help centre', Icons.help_outline_rounded),
    SettingsItem('Sign out', Icons.logout_rounded, tone: Tone.red),
  ];

  // null = not a screen (language sheet / sign out).
  static const _routes = [
    AppRoutes.pNotificationPrefs,
    AppRoutes.pSecurity,
    AppRoutes.pPayoutMethod,
    AppRoutes.pAvailability,
    AppRoutes.pCoverage,
    AppRoutes.pReverify,
    null,
    AppRoutes.pHelp,
    null,
  ];

  static Future<void> open() async {
    final i = await SettingsSheet.show(_items);
    if (i == null) return;
    final route = _routes[i];
    if (route != null) {
      Get.toNamed(route);
    } else if (i == _items.length - 1) {
      await signOut();
    } else {
      await pickLanguage();
    }
  }

  static Future<void> pickLanguage() async {
    final session = Get.find<SessionRepository>();
    final i = await AppSheets.choose(
      title: 'Language',
      options: const ['English', 'Urdu (اردو)'],
      initial: session.language.value == 'Urdu' ? 1 : 0,
      actionText: 'Save',
    );
    if (i == null) return;
    session.language.value = i == 1 ? 'Urdu' : 'English';
    AppToast.show(i == 1 ? 'Language set to Urdu' : 'Language set to English');
  }

  /// Sign-out dialog from Figma, shared by the settings list and P-38.
  static Future<void> signOut() async {
    final ok = await AppDialogs.confirm(
      title: 'Sign out of Needora?',
      message: 'You will need to verify your phone number to sign back in.',
      confirmText: 'Sign out',
      cancelText: 'Stay signed in',
      kind: DialogKind.warning,
    );
    if (!ok) return;
    await Get.find<SessionRepository>().signOut();
    Get.offAllNamed(AppRoutes.splash);
  }
}
