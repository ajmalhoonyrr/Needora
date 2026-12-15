import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';

/// C-53 Leave Needora (deactivate or delete the account).
class LeaveController extends GetxController {
  LeaveController({SessionRepository? session}) : _session = session ?? Get.find<SessionRepository>();

  final SessionRepository _session;

  /// 0 deactivate, 1 delete.
  final choice = 0.obs;
  final working = false.obs;

  Future<void> continueLeave() async {
    final delete = choice.value == 1;
    final ok = await AppDialogs.confirm(
      title: delete ? 'Delete your account?' : 'Deactivate your account?',
      message: delete
          ? 'Your account and data will be removed as per policy. This cannot be undone.'
          : 'Your profile will be hidden. Sign in again any time to reactivate it.',
      confirmText: delete ? 'Delete account' : 'Deactivate',
      cancelText: 'Keep my account',
      kind: DialogKind.danger,
    );
    if (!ok) return;
    if (!delete) {
      // no deactivate route on the backend yet (see backend-gaps.md)
      AppToast.show('Deactivation is not available yet. You can sign out or delete the account.', error: true);
      return;
    }
    working.value = true;
    String message;
    try {
      // DELETE /me records the request, the team closes the account within 7 days
      message = await _session.requestDeletion();
    } on ApiException catch (e) {
      working.value = false;
      AppToast.show(e.message, error: true);
      return;
    }
    await _session.signOut();
    working.value = false;
    AppToast.show(message);
    Get.offAllNamed(AppRoutes.splash);
  }

  void keepAccount() => Get.back();
}
