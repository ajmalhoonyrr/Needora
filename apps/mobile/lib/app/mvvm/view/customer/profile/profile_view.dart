import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/profile/profile_controller.dart';
import 'widgets/menu_card.dart';

/// C-30 My profile (tab inside the customer shell).
class CustomerProfileView extends GetView<CustomerProfileController> {
  const CustomerProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Obx(
      () => NTabPage(
        title: 'My profile',
        subtitle: c.subtitle,
        children: [
          MenuCard(items: [
            MenuItem('Edit profile', Icons.person_outline_rounded, Tone.blue, () => c.open(AppRoutes.cEditProfile)),
            MenuItem('Saved addresses', Icons.location_on_outlined, Tone.green, () => c.open(AppRoutes.cAddresses)),
            MenuItem('Saved professionals', Icons.favorite_border_rounded, Tone.red, () => c.open(AppRoutes.cSavedPros)),
            MenuItem('Payment history', Icons.account_balance_wallet_outlined, Tone.orange, () => c.open(AppRoutes.cPayments)),
            MenuItem('Notification preferences', Icons.notifications_none_rounded, Tone.teal,
                () => c.open(AppRoutes.cNotificationPrefs)),
            MenuItem('Language: English / اردو', Icons.translate_rounded, Tone.blue, c.chooseLanguage),
            MenuItem('Privacy and consent', Icons.verified_user_outlined, Tone.green, () => c.open(AppRoutes.cPrivacy)),
            MenuItem('Help and support', Icons.support_agent_rounded, Tone.teal, () => c.open(AppRoutes.cHelp)),
            MenuItem('Sign out', Icons.logout_rounded, Tone.orange, c.signOut),
          ]),
        ],
      ),
    );
  }
}
