import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/pro/profile/reviews_controller.dart';
import '../account/widgets/pro_tiles.dart';

/// P-21 Reviews Received.
class ReviewsView extends GetView<ReviewsController> {
  const ReviewsView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Reviews',
      subtitle: 'What customers say',
      body: [
        Obx(
          () => HeroCard(
            kicker: 'Average rating',
            value: controller.average,
            caption: controller.summary,
            badge: controller.topRated ? 'Top rated' : null,
          ),
        ),
        const SizedBox(height: 14),
        Obx(() {
          if (controller.reviews.isEmpty) {
            return const EmptyState(
              icon: Icons.star_border_rounded,
              title: 'No written reviews yet',
              message: 'Reviews from your customers will appear here.',
            );
          }
          return Column(children: [for (final r in controller.reviews) _row(r)]);
        }),
      ],
    );
  }

  Widget _row(ProReview review) {
    final low = review.stars <= 3;
    final String action;
    final Color color;
    if (low) {
      action = 'Report';
      color = AppColors.error;
    } else if (review.reply != null) {
      action = 'Replied';
      color = AppColors.green;
    } else {
      action = 'Reply';
      color = AppColors.blue;
    }
    return RowTile(
      title: '${review.name} · ${review.stars} stars',
      subtitle: review.text,
      extra: review.reply == null ? null : 'You: ${review.reply}',
      icon: Icons.star_border_rounded,
      tone: low ? Tone.red : Tone.orange,
      trailing: TrailText(action, color: color),
      onTap: () => low ? controller.report(review) : controller.reply(review),
    );
  }
}
