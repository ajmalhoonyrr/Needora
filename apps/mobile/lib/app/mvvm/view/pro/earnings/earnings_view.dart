import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/pro/earnings/earnings_controller.dart';
import '../account/widgets/pro_tiles.dart';
import 'widgets/daily_chart.dart';

/// P-18 Earnings & Payouts (tab).
class EarningsView extends GetView<EarningsController> {
  const EarningsView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Earnings',
      subtitle: 'This week',
      showBack: false,
      bottom: PrimaryButton(
        label: 'Request payout',
        icon: Icons.account_balance_wallet_outlined,
        onTap: controller.requestPayout,
      ),
      body: [
        Obx(
          () => HeroCard(
            kicker: 'Available balance',
            value: Fmt.rs(controller.balance.value),
            caption: controller.pending.value ? 'Payout requested · goes out Friday' : 'Next payout: Friday',
            badge: controller.pending.value ? 'Pending' : 'Weekly',
          ),
        ),
        const SizedBox(height: 14),
        Obx(() => DailyChart(values: controller.daily)),
        const SizedBox(height: 14),
        Obx(() {
          if (controller.txns.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No earnings yet',
              message: 'Completed jobs will show up here.',
            );
          }
          return Column(children: [for (final t in controller.txns) _txnRow(t)]);
        }),
      ],
    );
  }

  Widget _txnRow(EarningTxn txn) {
    return RowTile(
      title: txn.jobTitle,
      subtitle: '${txn.when} · ${txn.method}',
      icon: controller.iconFor(txn),
      tone: Tone.green,
      trailing: TrailText('+ ${Fmt.rs(txn.earning)}', color: AppColors.green),
      onTap: () => controller.openTxn(txn),
    );
  }
}
