import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../custom_widgets/password_sheet.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../repository/session_repository.dart';
import '../../../view/pro/account/widgets/prompt_dialog.dart';
import 'pro_settings_menu.dart';

/// P-38 Professional Account, Security & Privacy.
class SecurityController extends GetxController {
  SecurityController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  final devices = <String>['This phone · Sahiwal · Active now', 'Samsung A54 · Lahore · 2 days ago'].obs;

  RxString get phone => _repo.phone;
  RxBool get biometric => _repo.biometric;

  String get devicesLine => devices.length == 1 ? '1 device signed in' : '${devices.length} devices signed in';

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
    final verified = await PromptDialog.otp(formatted);
    if (!verified) return;
    phone.value = formatted;
    AppToast.show('Phone number updated');
  }

  Future<void> manageDevices() async {
    final i = await AppSheets.choose(
      title: 'Active devices',
      subtitle: 'Pick a device to sign it out.',
      options: devices.toList(),
      actionText: 'Sign out device',
    );
    if (i == null) return;
    if (i == 0) {
      AppToast.show('Use "Sign out this device" to sign out of this phone');
      return;
    }
    final name = devices[i].split(' · ').first;
    devices.removeAt(i);
    AppToast.show('Signed out of $name');
  }

  void openPrivacy() => Get.toNamed(AppRoutes.cPrivacy);

  void setBiometric(bool on) {
    biometric.value = on;
    AppToast.show(on ? 'Biometric unlock turned on' : 'Biometric unlock turned off');
  }

  Future<void> signOut() => ProSettingsMenu.signOut();

  void deleteAccount() => Get.toNamed(AppRoutes.cLeave);
}
