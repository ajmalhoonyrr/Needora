import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/active_job/safety_report_controller.dart';

/// P-31 Safety Report.
class SafetyReportView extends GetView<SafetyReportController> {
  const SafetyReportView({super.key});

  static const _types = [
    ('Unsafe site', 'Hazard on site', Icons.warning_amber_rounded, Tone.red),
    ('Threat or abuse', 'Behaviour concern', Icons.shield_outlined, Tone.red),
    ('Injury', 'Someone was hurt', Icons.personal_injury_outlined, Tone.orange),
  ];

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Safety Report',
      subtitle: 'Stop work and report an incident',
      tone: HeaderTone.red,
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Submit report',
            kind: ButtonKind.danger,
            loading: controller.sending.value,
            onTap: controller.submit,
          ),
        ),
        secondary: SecondaryButton(label: 'Stop work', onTap: controller.stopWork),
      ),
      body: [
        InfoBanner(
          text: 'If anyone is in danger, call emergency services first. Tap to call Rescue 1122.',
          tone: Tone.red,
          onTap: controller.callRescue,
        ),
        const SizedBox(height: 12),
        Obx(
          () => Column(
            children: [
              for (var i = 0; i < _types.length; i++)
                OptionCard(
                  title: _types[i].$1,
                  subtitle: _types[i].$2,
                  icon: _types[i].$3,
                  tone: _types[i].$4,
                  softIcon: true,
                  selected: controller.type.value == i,
                  onTap: () => controller.setType(i),
                ),
            ],
          ),
        ),
        Obx(
          () => LabeledField(
            label: 'What happened',
            controller: controller.detailsCtrl,
            hint: 'Add details...',
            maxLines: 3,
            error: controller.detailsError.value,
            onChanged: (_) => controller.detailsError.value = null,
          ),
        ),
      ],
    );
  }
}
