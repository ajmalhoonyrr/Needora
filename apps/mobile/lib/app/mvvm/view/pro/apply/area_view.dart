import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/apply/area_controller.dart';
import 'widgets/apply_steps.dart';

/// P-05 Service Area (step 4 of 6).
class ServiceAreaView extends GetView<ServiceAreaController> {
  const ServiceAreaView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Service Area',
      subtitle: 'Step 4 of 6 · Where will you work?',
      bottom: PrimaryButton(label: 'Set base & continue', onTap: controller.saveAndContinue),
      body: [
        const ApplySteps(current: 3),
        Obx(() => MapPreview(mode: MapMode.radius, radiusFactor: 0.3 + controller.radius.value / 25 * 0.6)),
        const SizedBox(height: 16),
        Obx(
          () => Row(
            children: [
              const Expanded(child: Text('SERVICE RADIUS', style: AppTextStyles.label)),
              Text(
                '${controller.radius.value.round()} km',
                style: AppTextStyles.bodyStrong.copyWith(color: AppColors.blue),
              ),
            ],
          ),
        ),
        Obx(
          () => SliderTheme(
            // plain track like Figma, no step dots and no extra side gap
            data: SliderTheme.of(context).copyWith(
              tickMarkShape: SliderTickMarkShape.noTickMark,
              trackHeight: 5,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Slider(
              value: controller.radius.value.clamp(1, 25),
              min: 1,
              max: 25,
              divisions: 24,
              activeColor: AppColors.blue,
              inactiveColor: AppColors.blueTint,
              onChanged: controller.setRadius,
            ),
          ),
        ),
        const SectionTitle('Preferred areas', top: 4),
        Obx(
          () => ChipGroup(
            options: controller.allAreas,
            selected: controller.selectedAreas,
            onTap: controller.toggleArea,
          ),
        ),
        const SectionTitle('Travel mode', top: 16),
        Obx(
          () => ChipGroup(
            options: ServiceAreaController.modes,
            selected: {controller.modeIndex},
            onTap: controller.setMode,
          ),
        ),
      ],
    );
  }
}
