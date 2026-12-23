/// Phone numbers the app dials. Rescue and police are the real Pakistan
/// numbers. The two Needora lines stay empty until they really exist, the app
/// then opens the chat or a support ticket instead of dialling a stranger.
class AppContacts {
  AppContacts._();

  static const rescue = '1122';
  static const police = '15';

  /// Masked number used for customer <-> professional calls (relay).
  static const callRelay = '';

  static bool get canCall => callRelay.isNotEmpty;

  /// Needora support / operations desk.
  static const support = '';
}
