import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/profile/notification_prefs_controller.dart';

/// C-46 Notification preferences.
class NotificationPrefsView extends GetView<NotificationPrefsController> {
  const NotificationPrefsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return NPage(
      title: 'Notifications',
      subtitle: 'Choose what you want to hear about',
      bottom: Obx(
        () => PrimaryButton(
          label: 'Save preferences',
          icon: Icons.check_rounded,
          loading: c.saving.value,
          onTap: c.save,
        ),
      ),
      body: [
        Obx(
          () => ToggleCard(rows: [
            ToggleRow(
              title: 'Job updates',
              subtitle: 'Accepted, on the way, completed',
              value: c.jobUpdates.value,
              onChanged: (v) => c.jobUpdates.value = v,
            ),
            ToggleRow(
              title: 'Quotes and payments',
              subtitle: 'New quotes and receipts',
              value: c.quoteUpdates.value,
              onChanged: (v) => c.quoteUpdates.value = v,
            ),
            ToggleRow(
              title: 'Safety alerts',
              subtitle: 'Cannot be turned off',
              value: true,
              onChanged: (_) => c.safetyLocked(),
            ),
            ToggleRow(
              title: 'Offers and tips',
              subtitle: 'Occasional promotions',
              value: c.offers.value,
              onChanged: (v) => c.offers.value = v,
            ),
            ToggleRow(
              title: 'SMS backup',
              subtitle: 'Send key updates by SMS',
              value: c.smsBackup.value,
              onChanged: (v) => c.smsBackup.value = v,
            ),
          ]),
        ),
      ],
    );
  }
}
