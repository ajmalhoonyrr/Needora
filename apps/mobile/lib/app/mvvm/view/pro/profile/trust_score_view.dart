import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/profile/trust_score_controller.dart';
import '../account/widgets/pro_tiles.dart';

/// P-19 Trust Score & Performance.
class TrustScoreView extends GetView<TrustScoreController> {
  const TrustScoreView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Trust Score',
      subtitle: 'How customers see you',
      bottom: SecondaryButton(label: 'Open related jobs', onTap: controller.openJobs),
      body: [
        Obx(
          () => HeroCard(
            kicker: 'Trust score',
            value: '${controller.score.value} / 100',
            caption: controller.label,
            badge: 'Live',
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => Row(
            children: [
              Expanded(child: StatBox(label: 'Completion', value: controller.completion, tone: Tone.green)),
              const SizedBox(width: 10),
              Expanded(child: StatBox(label: 'Response', value: controller.response)),
              const SizedBox(width: 10),
              Expanded(
                child: StatBox(label: 'Rating', value: controller.rating, tone: Tone.orange, onTap: controller.openReviews),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => RowTile(
            title: 'Response speed',
            subtitle: '${controller.answered} requests answered',
            icon: Icons.schedule_rounded,
            trailing: TrailText(controller.response),
          ),
        ),
        Obx(
          () => RowTile(
            title: 'Cancellations',
            subtitle: '${controller.cancelled} jobs cancelled',
            icon: Icons.verified_user_outlined,
            tone: Tone.green,
            trailing: TrailText(controller.cancelRate, color: AppColors.green),
          ),
        ),
        Obx(() {
          final open = controller.openDisputes;
          return RowTile(
            title: 'Disputes',
            subtitle: open == 0 ? 'None open' : '$open waiting for your reply',
            icon: Icons.gavel_rounded,
            tone: Tone.teal,
            trailing: TrailText('$open', color: open == 0 ? AppColors.teal : AppColors.error),
          );
        }),
      ],
    );
  }
}
