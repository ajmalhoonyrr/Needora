import 'package:get/get.dart';

import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';

/// P-37 Professional Notification Preferences.
class NotificationSettingsController extends GetxController {
  NotificationSettingsController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  // Phone level permission is simulated; it starts off like in Figma.
  final phoneAllowed = false.obs;
  final opening = false.obs;

  RxBool get payments => _repo.paymentAlerts;
  RxBool get tips => _repo.tipsAlerts;

  void jobRequestsLocked(bool _) => AppToast.show('New job requests always stay on for safety');

  /// Saved in notification_prefs with PATCH /me.
  Future<bool> _save() async {
    try {
      await Get.find<SessionRepository>().updateProfile({
        'notification_prefs': {'jobs': true, 'payments': payments.value, 'tips': tips.value},
      });
      return true;
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    final prefs = Get.find<SessionRepository>().user.value?['notification_prefs'];
    if (prefs is Map) {
      payments.value = prefs['payments'] != false;
      tips.value = prefs['tips'] == true;
    }
  }

  Future<void> setPayments(bool on) async {
    payments.value = on;
    if (!await _save()) {
      payments.value = !on;
      return;
    }
    AppToast.show(on ? 'Payment updates turned on' : 'Payment updates turned off');
  }

  Future<void> setTips(bool on) async {
    tips.value = on;
    if (!await _save()) {
      tips.value = !on;
      return;
    }
    AppToast.show(on ? 'Tips and offers turned on' : 'Tips and offers turned off');
  }

  Future<void> openPhoneSettings() async {
    opening.value = true;
    final opened = await DeviceService.openSettings();
    opening.value = false;
    if (!opened) {
      AppToast.show('Could not open the phone settings.', error: true);
      return;
    }
    // We cannot read the switch back, so trust the user turned it on.
    phoneAllowed.value = true;
    AppToast.show('Turn on Notifications for Needora there, then come back.');
  }
}
