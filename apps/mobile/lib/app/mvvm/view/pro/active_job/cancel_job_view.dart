import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/active_job/cancel_job_controller.dart';

/// P-26 Cancel Job.
class CancelJobView extends GetView<CancelJobController> {
  const CancelJobView({super.key});

  static const _reasons = [
    ('Emergency', 'Personal emergency', Icons.emergency_outlined, Tone.red),
    ('Customer unreachable', 'Could not contact customer', Icons.phone_outlined, Tone.orange),
    ('Cannot reach site', 'Travel problem', Icons.location_on_outlined, Tone.blue),
  ];

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Cancel Job',
      subtitle: 'Cancelling may affect your trust score',
      tone: HeaderTone.red,
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Request cancellation',
            kind: ButtonKind.danger,
            loading: controller.cancelling.value,
            onTap: controller.requestCancellation,
          ),
        ),
        secondary: SecondaryButton(label: 'Contact operations', onTap: controller.contactOperations),
      ),
      body: [
        const InfoBanner(text: 'Late cancellations lower your trust score.', tone: Tone.red),
        const SizedBox(height: 12),
        Obx(
          () => Column(
            children: [
              for (var i = 0; i < _reasons.length; i++)
                OptionCard(
                  title: _reasons[i].$1,
                  subtitle: _reasons[i].$2,
                  icon: _reasons[i].$3,
                  tone: _reasons[i].$4,
                  softIcon: true,
                  selected: controller.reason.value == i,
                  onTap: () => controller.reason.value = i,
                ),
            ],
          ),
        ),
        LabeledField(label: 'Details', controller: controller.detailsCtrl, hint: 'Add details...', maxLines: 3),
      ],
    );
  }
}
