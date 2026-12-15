import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/pro/active_job/quote_history_controller.dart';

/// P-28 Quote History.
class QuoteHistoryView extends GetView<QuoteHistoryController> {
  const QuoteHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Quote History',
      subtitle: 'Versions sent to the customer',
      bottom: ButtonPair(
        primary: PrimaryButton(label: 'Compare versions', onTap: controller.compare),
        secondary: Obx(
          () => SecondaryButton(
            label: controller.opening.value ? 'Checking...' : 'Open latest',
            onTap: controller.opening.value ? null : controller.openLatest,
          ),
        ),
      ),
      body: [
        Obx(() {
          if (controller.versions.isEmpty) {
            return const EmptyState(
              icon: Icons.request_quote_outlined,
              title: 'No quotes yet',
              message: 'Quotes you send to the customer will show here.',
            );
          }
          return Column(children: [for (final v in controller.versions) _versionRow(v)]);
        }),
        const SizedBox(height: 2),
        Obx(() => InfoBanner(text: controller.bannerText, icon: Icons.compare_arrows_rounded)),
      ],
    );
  }

  Widget _versionRow(QuoteVersion v) {
    final tone = switch (v.status) {
      'Approved' => Tone.green,
      'Revised' => Tone.orange,
      'Declined' => Tone.red,
      _ => Tone.blue,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListRowCard(
        title: 'Version ${v.version} · ${Fmt.rs(v.amount)}',
        subtitle: v.note,
        icon: Icons.request_quote_outlined,
        tone: tone,
        softIcon: true,
        trailing: Text(v.status, style: AppTextStyles.bodyStrong.copyWith(color: tone.onTint)),
      ),
    );
  }
}
