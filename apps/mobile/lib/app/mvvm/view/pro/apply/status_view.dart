import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/apply/status_controller.dart';

/// P-08 Application Status.
class ApplicationStatusView extends GetView<ApplicationStatusController> {
  const ApplicationStatusView({super.key});

  @override
  Widget build(BuildContext context) {
    // This is the only screen after submitting, so the phone back button
    // goes to the welcome screen instead of closing the app.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.back();
      },
      child: _page(),
    );
  }

  Widget _page() {
    return NPage(
      title: 'Application Status',
      subtitle: 'We are reviewing your details',
      onBack: controller.back,
      bottom: ButtonPair(primary: Obx(_primary), secondary: SecondaryButton(label: 'Contact support', onTap: controller.contactSupport)),
      body: [
        Obx(
          () => HeroCard(
            kicker: 'Status',
            value: controller.live.value ? 'Approved' : (controller.flagged ? 'Action needed' : 'Under review'),
            caption: controller.live.value ? 'Your profile is live for customers' : 'Usually takes 24-48 hours',
            badge: controller.live.value ? 'Live' : 'In progress',
          ),
        ),
        const SizedBox(height: 14),
        Obx(() => StepTimeline(steps: controller.steps)),
        const SizedBox(height: 14),
        Obx(
          () => controller.flagged
              ? InfoBanner(text: controller.flagText, tone: Tone.orange, icon: Icons.flag_outlined)
              : controller.live.value
                  ? const InfoBanner(text: 'You are approved. Open the dashboard to start taking jobs.', tone: Tone.green)
                  : const InfoBanner(
                      text: 'Thanks, your application is with our team. This screen updates by itself.',
                      tone: Tone.green,
                      icon: Icons.hourglass_top_rounded,
                    ),
        ),
      ],
    );
  }

  Widget _primary() {
    if (controller.flagged) {
      return PrimaryButton(label: 'Fix flagged items', onTap: controller.fixFlagged);
    }
    return PrimaryButton(
      label: 'Open dashboard',
      loading: !controller.live.value,
      onTap: controller.openDashboard,
    );
  }
}
