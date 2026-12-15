import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/session_repository.dart';

/// C-01 Splash & Session Check.
/// Valid session -> the right home. First run -> pick a mode, then
/// onboarding (customer) or the professional welcome screen.
class SplashController extends GetxController {
  SplashController({SessionRepository? session}) : _session = session ?? Get.find<SessionRepository>();

  final SessionRepository _session;

  final progress = 0.0.obs;

  /// Kept short so the logo never delays navigation (spec 2.5).
  Duration checkDelay = const Duration(milliseconds: 1600);

  @override
  void onReady() {
    super.onReady();
    _checkSession();
  }

  Future<void> _checkSession() async {
    const steps = 8;
    for (var i = 1; i <= steps; i++) {
      await Future.delayed(checkDelay ~/ steps);
      progress.value = i / steps;
    }
    // the screen was closed while we waited, nothing to open
    if (isClosed) return;

    if (_session.isSignedIn && _session.role != null) {
      final pro = _session.role == AppRole.professional;
      try {
        await _session.loadMe();
        Get.offAllNamed(pro ? AppRoutes.pShell : AppRoutes.cShell);
      } catch (_) {
        // token expired or server down: sign in again
        Get.offAllNamed(pro ? AppRoutes.pWelcome : AppRoutes.cPhone);
      }
      return;
    }

    final role = await _askRole();
    await _session.setRole(role);
    if (role == AppRole.professional) {
      Get.offAllNamed(AppRoutes.pWelcome);
    } else {
      Get.offAllNamed(_session.hasSeenOnboarding ? AppRoutes.cPhone : AppRoutes.cOnboarding);
    }
  }

  Future<AppRole> _askRole() async {
    int? picked;
    while (picked == null) {
      picked = await AppSheets.choose(
        title: 'How will you use Needora?',
        subtitle: 'You can switch later by signing out.',
        options: const ['I need a service', 'I am a professional'],
        initial: 0,
        actionText: 'Continue',
        dismissible: false,
      );
    }
    return picked == 1 ? AppRole.professional : AppRole.customer;
  }
}
