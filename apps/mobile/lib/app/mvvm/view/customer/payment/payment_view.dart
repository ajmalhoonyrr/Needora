import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/payment/payment_controller.dart';

/// C-23 Payment.
class PaymentView extends GetView<PaymentController> {
  const PaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    final amount = Fmt.rs(controller.amountDue);
    return NPage(
      title: 'Payment',
      subtitle: 'Choose how you would like to pay',
      bottom: Obx(
        () => PrimaryButton(
          label: 'Pay $amount',
          icon: Icons.lock_outline_rounded,
          loading: controller.paying.value,
          onTap: controller.pay,
        ),
      ),
      body: [
        AmountPanel(label: 'Amount due', amount: amount, caption: 'Secure payment protected by Needora'),
        const SizedBox(height: 16),
        Obx(
          () => Column(
            children: [
              if (controller.online.value) ...[
                _option(0, 'Debit or credit card', 'Pay on the gateway page', Icons.credit_card_rounded, Tone.blue),
                _option(1, 'Mobile wallet', 'JazzCash or Easypaisa', Icons.account_balance_wallet_outlined, Tone.green),
              ],
              _option(2, 'Cash on completion', 'Pay the professional directly', Icons.payments_outlined, Tone.orange),
            ],
          ),
        ),
        const InfoBanner(
          text: 'Your payment details are handled by the payment gateway and never stored in Needora.',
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
