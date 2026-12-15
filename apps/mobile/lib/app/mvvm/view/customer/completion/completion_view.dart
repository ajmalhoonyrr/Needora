import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/completion/completion_controller.dart';

/// C-22 Review the work.
class CompletionView extends GetView<CompletionController> {
  const CompletionView({super.key});

  @override
  Widget build(BuildContext context) {
    final photos = controller.photos;
    return NPage(
      title: 'Review the work',
      subtitle: '${controller.proFirst} marked the job as complete',
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Confirm completion',
            icon: Icons.check_rounded,
            kind: ButtonKind.success,
            loading: controller.confirming.value,
            onTap: controller.confirmCompletion,
          ),
        ),
        secondary: SecondaryButton(label: 'Report an issue', icon: Icons.flag_outlined, onTap: controller.reportIssue),
      ),
      body: [
        Row(
          children: [
            for (var i = 0; i < photos.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: PhotoTile(
                  image: photos[i].$1,
                  caption: photos[i].$2,
                  height: 92,
                  onTap: () => controller.openPhoto(i),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        DetailRows(rows: [
          ('Job', controller.job.title),
          ('Duration', controller.duration),
          ('Warranty', '7 days'),
        ]),
        const SizedBox(height: 14),
        const InfoBanner(
          text: 'Confirm only when you are satisfied. You can raise a dispute for 48 hours.',
          tone: Tone.orange,
        ),
      ],
    );
  }
}
