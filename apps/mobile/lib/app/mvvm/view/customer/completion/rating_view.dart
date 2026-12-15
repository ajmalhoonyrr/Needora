import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/completion/rating_controller.dart';

/// C-24 Rate your experience.
class RatingView extends GetView<RatingController> {
  const RatingView({super.key});

  @override
  Widget build(BuildContext context) {
    final pro = controller.pro;
    return NPage(
      title: 'Rate your experience',
      subtitle: 'Your feedback keeps Needora trusted',
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Submit review',
            icon: Icons.star_outline_rounded,
            loading: controller.submitting.value,
            onTap: controller.stars.value == 0 ? null : controller.submit,
          ),
        ),
        secondary: SecondaryButton(label: 'Skip for now', onTap: controller.skip),
      ),
      body: [
        Center(child: Avatar(image: pro.photo, name: pro.name, size: 88, circle: true)),
        const SizedBox(height: 12),
        Text(pro.name, textAlign: TextAlign.center, style: AppTextStyles.h3),
        const SizedBox(height: 10),
        Obx(
          () => Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      tooltip: '$i star${i > 1 ? 's' : ''}',
                      onPressed: () => controller.stars.value = i,
                      icon: Icon(
                        i <= controller.stars.value ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: AppColors.orange,
                        size: 38,
                      ),
                    ),
                ],
              ),
              Text(controller.label, style: AppTextStyles.small.copyWith(fontSize: 14)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Obx(
          () => ChipGroup(
            options: RatingController.tags,
            selected: controller.selectedTags.toSet(),
            onTap: controller.toggleTag,
          ),
        ),
        const SizedBox(height: 18),
        NoteBox(
          label: 'Write a review (optional)',
          controller: controller.review,
          hint: 'Tell others what went well...',
          maxLength: 500,
        ),
      ],
    );
  }
}
