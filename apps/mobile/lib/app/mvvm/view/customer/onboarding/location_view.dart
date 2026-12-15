import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/onboarding/location_controller.dart';

/// C-06 Location Setup.
class LocationView extends GetView<LocationController> {
  const LocationView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Where do you need help?',
      subtitle: 'We use your location to find nearby professionals',
      trailing: const HeaderPill('Step 4 of 4'),
      bottom: GestureDetector(
        onTap: controller.explainDisabled,
        child: Obx(
          () => PrimaryButton(
            label: 'Confirm location',
            icon: Icons.check_rounded,
            onTap: controller.canConfirm ? controller.confirm : null,
          ),
        ),
      ),
      body: [
        Obx(
          () => MapPreview(
            height: 170,
            chip: controller.choice.value == LocationChoice.current ? 'Detected via GPS' : null,
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OptionCard(
                title: 'Use my current location',
                subtitle: controller.detectedArea,
                icon: Icons.location_on_outlined,
                tone: Tone.green,
                selected: controller.choice.value == LocationChoice.current,
                onTap: controller.useCurrent,
              ),
              OptionCard(
                title: 'Enter address manually',
                subtitle: 'House number, street, area',
                icon: Icons.auto_awesome,
                selected: controller.choice.value == LocationChoice.manual,
                onTap: controller.useManual,
              ),
              if (controller.choice.value == LocationChoice.manual) ..._manualFields(),
              NField(
                label: 'Saved as',
                icon: Icons.home_outlined,
                controller: controller.labelController,
                textCapitalization: TextCapitalization.words,
                valid: controller.label.value.trim().isNotEmpty,
                error: controller.labelError,
                onChanged: (v) => controller.label.value = v,
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _manualFields() {
    return [
      NField(
        label: 'House and street',
        icon: Icons.signpost_outlined,
        hint: 'House 12, Street 4',
        controller: controller.lineController,
        textCapitalization: TextCapitalization.words,
        error: controller.lineError,
        onChanged: (v) => controller.line.value = v,
      ),
      const SizedBox(height: 12),
      NField(
        label: 'Area',
        icon: Icons.map_outlined,
        hint: 'Farid Town, Sahiwal',
        controller: controller.areaController,
        textCapitalization: TextCapitalization.words,
        error: controller.areaError,
        onChanged: (v) => controller.area.value = v,
      ),
      const SizedBox(height: 12),
    ];
  }
}
