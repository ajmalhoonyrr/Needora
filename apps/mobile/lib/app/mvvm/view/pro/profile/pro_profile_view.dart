import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/profile/pro_profile_controller.dart';
import '../account/widgets/pro_tiles.dart';

/// P-22 Profile, Categories, Skills & Portfolio (tab).
class ProProfileView extends GetView<ProProfileController> {
  const ProProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => NPage(
        title: 'My Profile',
        subtitle: '${controller.name.value} · ${controller.trade.value}',
        showBack: false,
        body: [
          GestureDetector(
            onTap: controller.openTrust,
            child: HeroCard(
              kicker: controller.verified ? 'Verified professional' : 'Professional',
              value: controller.name.value,
              caption: '${controller.city.value} · ${controller.years.value} years experience',
              badge: controller.verified ? 'Verified' : 'In review',
            ),
          ),
          const SectionTitle('Categories and skills', top: 18),
          ChipGroup(
            options: controller.chips,
            selected: controller.selectedChips,
            onTap: controller.toggleChip,
          ),
          const SectionTitle('Portfolio', top: 18),
          PhotoGrid(
            images: controller.portfolio.toList(),
            onAdd: controller.addPhoto,
            onRemove: controller.removePhoto,
          ),
          const SizedBox(height: 14),
          RowTile(
            title: 'Messages',
            subtitle: 'Chats with customers and Needora',
            icon: Icons.chat_bubble_outline_rounded,
            onTap: controller.openMessages,
          ),
          RowTile(
            title: 'Settings and support',
            subtitle: 'Notifications, security, help',
            icon: Icons.settings_outlined,
            onTap: controller.openSettings,
          ),
        ],
      ),
    );
  }
}
