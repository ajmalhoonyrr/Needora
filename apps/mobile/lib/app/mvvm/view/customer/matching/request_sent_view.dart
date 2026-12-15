import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/matching/request_sent_controller.dart';

/// C-18 Request sent.
class RequestSentView extends GetView<RequestSentController> {
  const RequestSentView({super.key});

  @override
  Widget build(BuildContext context) {
    final first = controller.pro.firstName;
    return NPage(
      title: 'Request sent',
      subtitle: 'We have notified your selected professional',
      bottom: ButtonPair(
        primary: PrimaryButton(label: 'Track request', icon: Icons.location_on_outlined, onTap: controller.trackRequest),
        secondary: SecondaryButton(label: 'Back to home', onTap: controller.backToHome),
      ),
      body: [
        Obx(() {
          final accepted = controller.accepted.value;
          return Column(
            children: [
              HaloIcon(icon: Icons.check_rounded, tone: accepted ? Tone.green : Tone.blue),
              const SizedBox(height: 18),
              Text(accepted ? '$first accepted' : 'Waiting for $first', style: AppTextStyles.h2.copyWith(fontSize: 22)),
              const SizedBox(height: 8),
              Text(
                accepted
                    ? '$first confirmed your visit. You can track the request now.'
                    : 'Most professionals reply within 5 minutes. You will get a notification.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 20),
              StepTimeline(
                steps: [
                  const TimelineStep('Request sent', 'Just now', StepStatus.done),
                  TimelineStep(
                    'Professional response',
                    accepted ? 'Accepted by ${controller.pro.name}' : 'Waiting for ${controller.pro.name}',
                    accepted ? StepStatus.done : StepStatus.current,
                  ),
                  TimelineStep('Visit scheduled', controller.job.when, accepted ? StepStatus.current : StepStatus.pending),
                  const TimelineStep('Quote and approval', 'After inspection', StepStatus.pending),
                ],
              ),
            ],
          );
        }),
      ],
    );
  }
}
