import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/payment/gateway_controller.dart';

/// C-55 Pay securely.
class GatewayView extends GetView<GatewayController> {
  const GatewayView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Pay securely',
      subtitle: 'You will be redirected to the gateway',
      bottom: Obx(
        () => PrimaryButton(
          label: 'Continue to secure gateway',
          icon: Icons.lock_outline_rounded,
          loading: controller.redirecting.value,
          onTap: controller.continueToGateway,
        ),
      ),
      body: [
        AmountPanel(label: 'Amount due', amount: Fmt.rs(controller.amountDue), caption: controller.job.title),
        const SizedBox(height: 16),
        Obx(
          () => Column(
            children: [
              _option(0, 'Debit or credit card', 'Coming soon', Icons.credit_card_rounded, Tone.blue),
              _option(1, 'JazzCash', 'Coming soon', Icons.account_balance_wallet_outlined, Tone.red),
              _option(2, 'Easypaisa', 'Coming soon', Icons.account_balance_wallet_outlined, Tone.green),
              _option(3, 'Cash on completion', 'Pay the professional', Icons.payments_outlined, Tone.orange),
            ],
          ),
        ),
        const InfoBanner(
          text: 'Card details are entered on the gateway page and never stored by Needora.',
          tone: Tone.green,
          icon: Icons.lock_outline_rounded,
        ),
      ],
    );
  }

  Widget _option(int i, String title, String subtitle, IconData icon, Tone tone) {
    return OptionCard(
      title: title,
      subtitle: subtitle,
      icon: icon,
      tone: tone,
      selected: controller.method.value == i,
      onTap: () => controller.method.value = i,
    );
  }
}
