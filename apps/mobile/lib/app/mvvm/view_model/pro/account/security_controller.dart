import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../custom_widgets/password_sheet.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';
import '../../../view/pro/account/widgets/prompt_dialog.dart';
import 'pro_settings_menu.dart';

/// P-38 Professional Account, Security & Privacy.
class SecurityController extends GetxController {
  SecurityController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  /// Phones and browsers signed in to this account, from GET /me/sessions.
  final devices = <Map<String, dynamic>>[].obs;

  RxString get phone => _repo.phone;

  String get devicesLine {
    if (devices.isEmpty) return 'See where you are signed in';
    return devices.length == 1 ? '1 device signed in' : '${devices.length} devices signed in';
  }

  @override
  void onInit() {
    super.onInit();
    _loadDevices().catchError((_) {});
  }

  Future<void> _loadDevices() async => devices.assignAll(await _session.loadDevices());

  static String _deviceName(Map<String, dynamic> d) =>
      d['current'] == true ? '${d['device']} · This device' : '${d['device']} · ${ProRepository.when(d['last_seen_at'])}';

  SessionRepository get _session => Get.find<SessionRepository>();

  // read through user so the tile changes once a password is saved
  bool get hasPassword => _session.user.value?['has_password'] == true;

  Future<void> setPassword() =>
      changePassword((password, current) => _session.setPassword(password, current: current), hasPassword);

  Future<void> changePhone() async {
    final number = await PromptDialog.show(
      title: 'Change phone number',
      message: 'We will send a code to the new number to confirm it.',
      label: 'New mobile number',
      hint: '300 1234567',
      confirmText: 'Send code',
      digits: 10,
      validator: Validators.pkPhone,
    );
    if (number == null) return;
    final formatted = '+92 ${number.substring(0, 3)} ${number.substring(3)}';
    try {
      await _session.sendPhoneCode(number);
      final code = await PromptDialog.otp(formatted);
      if (code == null) return;
      await _session.changePhone(number, code);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    }
    phone.value = formatted;
    AppToast.show('Phone number updated. Use it the next time you sign in.');
  }

  Future<void> manageDevices() async {
    try {
      await _loadDevices();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    }
    final i = await AppSheets.choose(
      title: 'Active devices',
      subtitle: 'Pick a device to sign it out.',
      options: [for (final d in devices) _deviceName(d)],
      actionText: 'Sign out device',
    );
    if (i == null) return;
    final device = devices[i];
    if (device['current'] == true) {
      AppToast.show('Use "Sign out this device" to sign out of this phone');
      return;
    }
    try {
      await _session.signOutDevice(device['id'] as String);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    }
    devices.removeAt(i);
    AppToast.show('Signed out of ${device['device']}');
  }

  void openPrivacy() => Get.toNamed(AppRoutes.cPrivacy);

  Future<void> signOut() => ProSettingsMenu.signOut();

  void deleteAccount() => Get.toNamed(AppRoutes.cLeave);
}
