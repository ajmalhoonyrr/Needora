import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/matching/pro_profile_controller.dart';
import 'widgets/pro_header.dart';

/// C-17 Professional profile.
class ProProfileView extends GetView<ProProfileController> {
  const ProProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final pro = controller.pro;
    final index = controller.matchIndex;
    return NPage(
      title: 'Professional profile',
      subtitle: 'Verified by Needora',
      trailing: index == null ? null : HeaderPill('Match ${index + 1} of 3'),
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Request this professional',
            icon: Icons.check_rounded,
            loading: controller.requesting.value,
            onTap: controller.requestPro,
          ),
        ),
        secondary: SecondaryButton(
          label: 'Message first',
          icon: Icons.chat_bubble_outline_rounded,
          onTap: controller.messageFirst,
        ),
      ),
      body: [
        ProHeader(name: pro.name, line: '${pro.trade} · ${pro.years} years experience', photo: pro.photo),
        Align(
          alignment: Alignment.centerRight,
          child: Obx(
            () => TextButton.icon(
              onPressed: controller.toggleSave,
              icon: Icon(controller.isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  size: 18, color: controller.isSaved ? AppColors.error : AppColors.blue),
              label: Text(controller.isSaved ? 'Saved' : 'Save professional',
                  style: AppTextStyles.small.copyWith(color: AppColors.blue, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: _stat('${pro.rating}', 'Rating')),
            const SizedBox(width: 12),
            Expanded(child: _stat('${pro.jobs}', 'Jobs done')),
            const SizedBox(width: 12),
            Expanded(child: _stat(pro.distance, 'Away')),
          ],
        ),
        const SizedBox(height: 18),
        Obx(
          () => ChipGroup(
            options: pro.skills,
            selected: {controller.selectedSkill.value},
            onTap: (i) => controller.selectedSkill.value = i,
          ),
        ),
        const SizedBox(height: 18),
        _reviewCard(),
      ],
    );
  }

  Widget _stat(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.h3.copyWith(fontSize: 19)),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget _reviewCard() {
    return NCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Avatar(image: AppImages.sana, size: 44, circle: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sana R.', style: AppTextStyles.bodyStrong),
                    Text('2 weeks ago', style: AppTextStyles.caption),
                  ],
                ),
              ),
              const StarRow(count: 5),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Arrived on time, fixed the kitchen leak in under an hour and cleaned up properly. Would book again.',
            style: AppTextStyles.small.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
