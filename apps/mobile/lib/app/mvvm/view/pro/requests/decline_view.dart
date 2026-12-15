import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/requests/decline_controller.dart';

/// P-25 Decline Request.
class DeclineView extends GetView<DeclineController> {
  const DeclineView({super.key});

  static const _reasons = [
    ('Too far away', 'Outside my comfortable range', Icons.location_on_outlined, Tone.blue),
    ('Not my skill', 'Outside my categories', Icons.build_outlined, Tone.teal),
    ('Busy right now', 'Already on another job', Icons.schedule_rounded, Tone.orange),
    ('Other', 'Add a short note', Icons.chat_bubble_outline_rounded, Tone.slate),
  ];

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Decline Request',
      subtitle: 'Tell us why you are declining',
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Submit decline',
            kind: ButtonKind.danger,
            loading: controller.submitting.value,
            onTap: controller.submit,
          ),
        ),
        secondary: SecondaryButton(label: 'Keep request', onTap: controller.keep),
      ),
      body: [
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
                  onTap: () => controller.setReason(i),
                ),
            ],
          ),
        ),
        Obx(
          () => LabeledField(
            label: controller.reason.value == 3 ? 'Note' : 'Note (optional)',
            controller: controller.noteCtrl,
            hint: 'Add details...',
            maxLines: 3,
            error: controller.noteError.value,
            onChanged: (_) => controller.noteError.value = null,
          ),
        ),
      ],
    );
  }
}
