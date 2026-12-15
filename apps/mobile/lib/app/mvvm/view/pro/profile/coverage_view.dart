import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/profile/coverage_controller.dart';

/// P-41 Service Coverage & Area Editor.
class CoverageView extends GetView<CoverageController> {
  const CoverageView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Service Coverage',
      subtitle: 'Edit where you work',
      bottom: Obx(
        () => PrimaryButton(label: 'Save coverage', loading: controller.saving.value, onTap: controller.save),
      ),
      body: [
        Obx(() => MapPreview(mode: MapMode.radius, height: 230, radiusFactor: controller.mapFactor)),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(child: Text('SERVICE RADIUS', style: AppTextStyles.label)),
            Obx(
              () => Text(
                '${controller.radius.value.round()} km',
                style: AppTextStyles.bodyStrong.copyWith(color: AppColors.blue),
              ),
            ),
          ],
        ),
        Obx(
          () => SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.blue,
              inactiveTrackColor: const Color(0xFFE6ECF3),
              thumbColor: AppColors.blue,
              activeTickMarkColor: Colors.transparent,
              inactiveTickMarkColor: Colors.transparent,
              overlayColor: AppColors.blue.withValues(alpha: 0.12),
              trackHeight: 5,
            ),
            child: Slider(
              value: controller.radius.value,
              min: 1,
              max: 25,
              divisions: 24,
              label: '${controller.radius.value.round()} km',
              onChanged: controller.setRadius,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Obx(
          () => ChipGroup(
            options: controller.areaOptions,
            selected: controller.selectedAreas,
            onTap: controller.toggleArea,
          ),
        ),
      ],
    );
  }
}
