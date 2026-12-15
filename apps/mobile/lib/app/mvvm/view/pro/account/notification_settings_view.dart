import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/account/notification_settings_controller.dart';
import 'widgets/pro_tiles.dart';

/// P-37 Professional Notification Preferences.
class NotificationSettingsView extends GetView<NotificationSettingsController> {
  const NotificationSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Notification Settings',
      subtitle: 'Choose what you hear about',
      bottom: Obx(
        () => PrimaryButton(
          label: 'Open phone settings',
          loading: controller.opening.value,
          onTap: controller.openPhoneSettings,
        ),
      ),
      body: [
        ToggleTile(
          title: 'New job requests',
          subtitle: 'Always on for safety',
          value: true,
          onChanged: controller.jobRequestsLocked,
        ),
        Obx(
          () => ToggleTile(
            title: 'Payment updates',
            subtitle: 'Payouts and earnings',
            value: controller.payments.value,
            onChanged: controller.setPayments,
          ),
        ),
        Obx(
          () => ToggleTile(
            title: 'Tips and offers',
            subtitle: 'Optional',
            value: controller.tips.value,
            onChanged: controller.setTips,
          ),
        ),
        Obx(
          () => controller.phoneAllowed.value
              ? const InfoBanner(
                  text: 'Notifications are on for Needora Pro.',
                  tone: Tone.green,
                  icon: Icons.notifications_active_outlined,
                )
              : const InfoBanner(
                  text: 'Notifications are off in your phone settings.',
                  tone: Tone.orange,
                  icon: Icons.notifications_off_outlined,
                ),
        ),
      ],
    );
  }
}
