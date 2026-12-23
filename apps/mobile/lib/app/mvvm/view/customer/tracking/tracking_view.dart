import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/customer/tracking/tracking_controller.dart';

/// C-19 Live tracking.
class TrackingView extends GetView<TrackingController> {
  const TrackingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => NPage(
        title: controller.title,
        subtitle: controller.subtitle,
        trailing: controller.job.isActive ? HeaderPill('Options', onTap: controller.openOptions) : null,
        bottom: ButtonPair(
          primary: PrimaryButton(label: 'Chat with ${controller.first}', icon: Icons.chat_bubble_outline_rounded, onTap: controller.chat),
          secondary: SecondaryButton(label: 'Call ${controller.first}', icon: Icons.call_outlined, onTap: controller.call),
        ),
        body: [
          MapPreview(mode: MapMode.route, chip: controller.mapChip, chipIcon: Icons.schedule_rounded, height: 200),
          const SizedBox(height: 14),
          _proCard(),
          const SizedBox(height: 14),
          ..._statusBanner(controller.first),
          StepTimeline(steps: controller.steps),
        ],
      ),
    );
  }

  Widget _proCard() {
    final pro = controller.pro;
    return NCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Avatar(image: pro.photo, name: pro.name, size: 64),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pro.name, style: AppTextStyles.bodyStrong.copyWith(fontSize: 16)),
                const SizedBox(height: 2),
                Text([pro.trade, pro.vehicle].where((s) => s.isNotEmpty).join(' · '), style: AppTextStyles.small),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.star_outline_rounded, size: 16, color: AppColors.orange),
                    const SizedBox(width: 4),
                    Text(pro.ratingText, style: AppTextStyles.caption.copyWith(color: AppColors.navy, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
          Text(Fmt.rs(controller.price), style: AppTextStyles.bodyStrong.copyWith(color: AppColors.blue)),
        ],
      ),
    );
  }

  /// Only shown when the customer has something to do.
  List<Widget> _statusBanner(String first) {
    Widget banner;
    switch (controller.status.value) {
      case JobStatus.quoteReceived:
        banner = InfoBanner(
          text: 'Quote received · Review quote',
          icon: Icons.request_quote_outlined,
          onTap: controller.openQuote,
        );
      case JobStatus.inProgress:
        banner = InfoBanner(text: '$first is working on it', tone: Tone.teal, icon: Icons.handyman_outlined);
      case JobStatus.workDone:
        banner = InfoBanner(
          text: 'Work marked complete · Review the work',
          tone: Tone.green,
          icon: Icons.task_alt_rounded,
          onTap: controller.reviewWork,
        );
      default:
        return const [];
    }
    return [banner, const SizedBox(height: 14)];
  }
}
