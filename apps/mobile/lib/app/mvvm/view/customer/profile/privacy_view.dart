import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/profile/privacy_controller.dart';

/// C-48 Privacy and data.
class PrivacyView extends GetView<PrivacyController> {
  const PrivacyView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return NPage(
      title: 'Privacy and data',
      subtitle: 'You control how your data is used',
      body: [
        Obx(
          () => ToggleCard(rows: [
            ToggleRow(
              title: 'Location access',
              subtitle: 'Find professionals near you',
              value: c.locationAccess.value,
              onChanged: c.setLocation,
            ),
            ToggleRow(
              title: 'AI photo analysis',
              subtitle: 'Assess problems from photos',
              value: c.aiPhotos.value,
              onChanged: c.setAiPhotos,
            ),
            ToggleRow(
              title: 'Marketing messages',
              subtitle: 'Offers and updates',
              value: c.marketing.value,
              onChanged: c.setMarketing,
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Obx(
          () => ListRowCard(
            title: c.hasPassword ? 'Change password' : 'Set a password',
            subtitle: c.hasPassword ? 'Sign in with your number and password' : 'Sign in without waiting for a code',
            icon: Icons.password_rounded,
            onTap: c.setPassword,
          ),
        ),
        const SizedBox(height: 14),
        ListRowCard(
          title: 'Download my data',
          subtitle: 'Get a copy of your information',
          icon: Icons.file_download_outlined,
          onTap: c.downloadData,
        ),
        const SizedBox(height: 14),
        ListRowCard(
          title: 'Delete my data',
          subtitle: 'Request removal under policy',
          icon: Icons.delete_outline_rounded,
          tone: Tone.red,
          onTap: c.deleteData,
        ),
      ],
    );
  }
}
