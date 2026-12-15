import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/earnings/payout_request_controller.dart';

/// P-34 Payout Request & Batch Status.
class PayoutRequestView extends GetView<PayoutRequestController> {
  const PayoutRequestView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Request Payout',
      subtitle: 'Withdraw your available balance',
      bottom: Obx(
        () => ButtonPair(
          primary: PrimaryButton(
            label: controller.pending.value ? 'Payout requested' : 'Request payout',
            icon: Icons.account_balance_wallet_outlined,
            loading: controller.sending.value,
            // nothing to withdraw yet, so keep the button off
            onTap: controller.pending.value || controller.balance.value <= 0 ? null : controller.request,
          ),
          // Stays tappable so a toast can explain why it does nothing yet.
          secondary: Opacity(
            opacity: controller.pending.value ? 1 : 0.5,
            child: SecondaryButton(label: 'Cancel while pending', onTap: controller.cancel),
          ),
        ),
      ),
      body: [
        GestureDetector(
          onTap: controller.changeMethod,
          child: Obx(
            () => HeroCard(
              kicker: 'Available',
              value: Fmt.rs(controller.balance.value),
              caption: controller.destination,
              badge: controller.pending.value ? 'Pending' : (controller.balance.value > 0 ? 'Ready' : 'Nothing yet'),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: LinkText('Change payout method', onTap: controller.changeMethod),
          ),
        ),
        const SizedBox(height: 8),
        Obx(() => StepTimeline(steps: controller.steps)),
        const SizedBox(height: 14),
        const InfoBanner(text: 'Payouts go out every Friday.', icon: Icons.event_outlined),
        const SizedBox(height: 10),
        const InfoBanner(
          text: 'Cash jobs are paid to you directly, so only online payments add to this balance.',
          icon: Icons.payments_outlined,
        ),
      ],
    );
  }
}
