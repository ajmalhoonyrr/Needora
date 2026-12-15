import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/profile/leave_controller.dart';

/// C-53 Leave Needora?
class LeaveView extends GetView<LeaveController> {
  const LeaveView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return NPage(
      title: 'Leave Needora?',
      subtitle: 'Choose what you would like to do',
      tone: HeaderTone.red,
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            kind: ButtonKind.danger,
            loading: c.working.value,
            onTap: c.continueLeave,
          ),
        ),
        secondary: SecondaryButton(label: 'Keep my account', onTap: c.keepAccount),
      ),
      body: [
        Obx(
          () => Column(
            children: [
              OptionCard(
                title: 'Deactivate temporarily',
                subtitle: 'Hide your account. Reactivate anytime.',
                icon: Icons.lock_outline_rounded,
                tone: Tone.orange,
                selected: c.choice.value == 0,
                onTap: () => c.choice.value = 0,
              ),
              OptionCard(
                title: 'Delete permanently',
                subtitle: 'Remove account and data per policy.',
                icon: Icons.delete_outline_rounded,
                tone: Tone.red,
                selected: c.choice.value == 1,
                onTap: () => c.choice.value = 1,
              ),
            ],
          ),
        ),
        const InfoBanner(
          text: 'Active jobs must be completed or cancelled first. Retention rules apply.',
          tone: Tone.orange,
        ),
      ],
    );
  }
}
