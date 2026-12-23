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
          label: controller.method.value == 3
              ? 'Pay cash'
              : controller.waiting.value
                  ? 'Check payment'
                  : 'Continue to secure gateway',
          icon: controller.waiting.value ? Icons.refresh_rounded : Icons.lock_outline_rounded,
          loading: controller.redirecting.value,
          onTap: controller.next,
        ),
      ),
      body: [
        AmountPanel(label: 'Amount due', amount: Fmt.rs(controller.amountDue), caption: controller.job.title),
        const SizedBox(height: 16),
        Obx(
          () => Column(
            children: [
              if (controller.testMode.value)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: InfoBanner(
                    text: 'Test mode: you will see a practice page and no real money moves.',
                    tone: Tone.orange,
                    icon: Icons.info_outline_rounded,
                  ),
                ),
              if (controller.online.value) ...[
                _option(0, 'Debit or credit card', 'Visa or Mastercard', Icons.credit_card_rounded, Tone.blue),
                _option(1, 'JazzCash', 'Mobile wallet', Icons.account_balance_wallet_outlined, Tone.red),
                _option(2, 'Easypaisa', 'Mobile wallet', Icons.account_balance_wallet_outlined, Tone.green),
              ],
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
      onTap: () => controller.choose(i),
    );
  }
}
