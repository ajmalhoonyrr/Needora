import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/session_repository.dart';

/// C-30 My profile tab.
class CustomerProfileController extends GetxController {
  CustomerProfileController({SessionRepository? session}) : _session = session ?? Get.find<SessionRepository>();

  final SessionRepository _session;

  static const languages = ['English', 'Urdu (اردو)'];

  String get subtitle => '${_session.customerName.value} · +92 ${_session.customerPhone.value}';

  void open(String route) => Get.toNamed(route);

  Future<void> chooseLanguage() async {
    final current = _session.language.value == 'English' ? 0 : 1;
    final picked = await AppSheets.choose(title: 'Language', options: languages, initial: current, actionText: 'Save');
    if (picked == null) return;
    _session.language.value = picked == 1 ? 'Urdu' : 'English';
    AppToast.show('Language set to ${languages[picked]}');
  }

  Future<void> signOut() async {
    final ok = await AppDialogs.confirm(
      title: 'Sign out of Needora?',
      message: 'You will need to verify your phone number to sign back in.',
      confirmText: 'Sign out',
      cancelText: 'Stay signed in',
      kind: DialogKind.warning,
    );
    if (!ok) return;
    await _session.signOut();
    Get.offAllNamed(AppRoutes.splash);
  }
}
