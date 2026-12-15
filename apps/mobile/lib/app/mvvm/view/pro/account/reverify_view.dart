import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/account/reverify_controller.dart';
import 'widgets/pro_tiles.dart';

/// P-40 Reverification & Document Resubmission.
class ReverifyView extends GetView<ReverifyController> {
  const ReverifyView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Reverification',
      subtitle: 'Update your documents',
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Upload replacement',
            loading: controller.uploading.value,
            onTap: controller.uploadReplacement,
          ),
        ),
        secondary: Obx(
          () => SecondaryButton(
            label: controller.sending.value ? 'Sending...' : 'Answer officer query',
            onTap: controller.sending.value ? null : controller.answerQuery,
          ),
        ),
      ),
      body: [
        Obx(() {
          final reason = controller.reason;
          if (reason != null && reason.isNotEmpty) {
            return InfoBanner(text: reason, tone: Tone.orange, icon: Icons.flag_outlined);
          }
          return controller.certificateUploaded.value
              ? const InfoBanner(
                  text: 'Certificate received. An officer will check it within 48 hours.',
                  tone: Tone.green,
                )
              : const InfoBanner(
                  text: 'Upload your trade certificate to keep your profile trusted.',
                  tone: Tone.orange,
                  icon: Icons.schedule_rounded,
                );
        }),
        const SizedBox(height: 14),
        Obx(() {
          final done = controller.certificateUploaded.value;
          return RowTile(
            title: 'Trade certificate',
            subtitle: controller.docStatus('CERTIFICATE'),
            icon: Icons.workspace_premium_outlined,
            tone: Tone.orange,
            trailing: TrailText(done ? 'Sent' : 'Upload', color: done ? AppColors.green : AppColors.warning),
            onTap: done ? null : controller.uploadReplacement,
          );
        }),
        Obx(() {
          final cnic = controller.docStatus('CNIC_FRONT');
          final ok = cnic == 'Verified';
          return RowTile(
            title: 'CNIC',
            subtitle: cnic,
            icon: Icons.credit_card_rounded,
            tone: Tone.green,
            trailing: TrailText(ok ? 'Done' : 'Check', color: ok ? AppColors.green : AppColors.warning),
          );
        }),
        const SizedBox(height: 4),
        Obx(
          () => LabeledField(
            label: 'Reply to officer',
            controller: controller.reply,
            hint: 'Add details...',
            maxLines: 3,
            error: controller.replyError.value,
            onChanged: (_) => controller.replyError.value = null,
          ),
        ),
      ],
    );
  }
}
