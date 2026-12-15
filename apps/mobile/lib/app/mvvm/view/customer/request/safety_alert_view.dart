import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/request/safety_alert_controller.dart';
import 'widgets/precaution_list.dart';

/// C-14 Safety Alert.
class SafetyAlertView extends GetView<SafetyAlertController> {
  const SafetyAlertView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Stay safe first',
      subtitle: 'Take these steps while help is on the way',
      tone: HeaderTone.red,
      bottom: ButtonPair(
        primary: PrimaryButton(
          label: 'Request urgent help',
          icon: Icons.auto_awesome,
          kind: ButtonKind.danger,
          onTap: controller.requestUrgentHelp,
        ),
        secondary: SecondaryButton(
          label: 'I have taken precautions',
          icon: Icons.check_rounded,
          onTap: controller.precautionsTaken,
        ),
      ),
      body: [
        const Center(child: HaloIcon(icon: Icons.auto_awesome, tone: Tone.red, size: 72)),
        const SizedBox(height: 16),
        Text(controller.headline, textAlign: TextAlign.center, style: AppTextStyles.h2.copyWith(fontSize: 22)),
        const SizedBox(height: 10),
        Text(controller.reason, textAlign: TextAlign.center, style: AppTextStyles.body),
        const SizedBox(height: 16),
        Obx(
          () => PrecautionList(
            steps: controller.steps,
            done: controller.done.toSet(),
            current: controller.currentStep,
            onTap: controller.toggle,
          ),
        ),
      ],
    );
  }
}
