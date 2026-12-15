import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/account/security_controller.dart';
import 'widgets/pro_tiles.dart';

/// P-38 Professional Account, Security & Privacy.
class SecurityView extends GetView<SecurityController> {
  const SecurityView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Account & Security',
      subtitle: 'Manage your account',
      bottom: ButtonPair(
        primary: SecondaryButton(label: 'Sign out this device', onTap: controller.signOut),
        secondary: PrimaryButton(label: 'Delete account', kind: ButtonKind.danger, onTap: controller.deleteAccount),
      ),
      body: [
        Obx(
          () => RowTile(
            title: 'Phone number',
            subtitle: controller.phone.value,
            icon: Icons.phone_outlined,
            trailing: const TrailText('Change'),
            onTap: controller.changePhone,
          ),
        ),
        Obx(
          () => RowTile(
            title: 'Password',
            subtitle: controller.hasPassword ? 'Set, you can sign in with it' : 'Not set, you sign in with a code',
            icon: Icons.password_rounded,
            tone: Tone.blue,
            trailing: TrailText(controller.hasPassword ? 'Change' : 'Set'),
            onTap: controller.setPassword,
          ),
        ),
        Obx(
          () => RowTile(
            title: 'Active devices',
            subtitle: controller.devicesLine,
            icon: Icons.lock_outline_rounded,
            tone: Tone.teal,
            trailing: const TrailText('Manage'),
            onTap: controller.manageDevices,
          ),
        ),
        RowTile(
          title: 'Privacy',
          subtitle: 'Data and permissions',
          icon: Icons.verified_user_outlined,
          tone: Tone.green,
          onTap: controller.openPrivacy,
        ),
        Obx(
          () => ToggleTile(
            title: 'Biometric unlock',
            subtitle: 'Use fingerprint or face',
            value: controller.biometric.value,
            onChanged: controller.setBiometric,
          ),
        ),
      ],
    );
  }
}
