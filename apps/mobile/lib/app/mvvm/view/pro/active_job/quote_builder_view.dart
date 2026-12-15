import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/active_job/quote_builder_controller.dart';

/// P-14 Quote Builder.
class QuoteBuilderView extends GetView<QuoteBuilderController> {
  const QuoteBuilderView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Quote Builder',
      subtitle: 'Itemise labour and materials',
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Send quote to customer',
            icon: Icons.send_outlined,
            loading: controller.sending.value,
            onTap: controller.send,
          ),
        ),
        secondary: SecondaryButton(label: 'Save draft', onTap: controller.saveDraft),
      ),
      body: [
        Obx(() => DetailRows(rows: controller.rows, emphasizeLast: true, compact: true)),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: 'Add line item',
            controller: controller.itemCtrl,
            icon: Icons.build_outlined,
            hint: 'Describe the work or part',
            error: controller.itemError.value,
            onChanged: (_) => controller.itemError.value = null,
          ),
        ),
        const SizedBox(height: 12),
        Obx(
          () => ChipGroup(
            options: QuoteBuilderController.kinds,
            selected: {controller.kind.value},
            onTap: controller.setKind,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: 'Amount (Rs)',
            controller: controller.amountCtrl,
            icon: Icons.account_balance_wallet_outlined,
            hint: 'Rs 0',
            keyboardType: TextInputType.number,
            error: controller.amountError.value,
            onChanged: (_) => controller.amountError.value = null,
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: LinkText('+ Add line', onTap: controller.addLine),
        ),
        const SizedBox(height: 8),
        const InfoBanner(text: 'Customer must approve the quote before work starts.', icon: Icons.info_outline_rounded),
      ],
    );
  }
}
