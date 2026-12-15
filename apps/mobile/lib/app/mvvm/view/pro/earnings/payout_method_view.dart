import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/earnings/payout_method_controller.dart';

/// P-33 Payout Method Setup / Edit.
class PayoutMethodView extends GetView<PayoutMethodController> {
  const PayoutMethodView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Payout Method',
      subtitle: 'Add or edit where you get paid',
      bottom: Obx(
        () => PrimaryButton(label: 'Save method', loading: controller.saving.value, onTap: controller.save),
      ),
      body: [
        Obx(
          () => Column(
            children: [
              for (var i = 0; i < PayoutMethodController.options.length; i++)
                OptionCard(
                  title: PayoutMethodController.options[i].name,
                  subtitle: PayoutMethodController.options[i].subtitle,
                  icon: PayoutMethodController.options[i].icon,
                  tone: PayoutMethodController.options[i].tone,
                  softIcon: true,
                  selected: controller.selected.value == i,
                  onTap: () => controller.pick(i),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Obx(
          () => LabeledField(
            label: 'Account title',
            controller: controller.title,
            icon: Icons.person_outline_rounded,
            error: controller.titleError.value,
            onChanged: (_) => controller.titleError.value = null,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: controller.isBank ? 'IBAN' : 'Mobile number',
            controller: controller.account,
            icon: controller.isBank ? Icons.credit_card_rounded : Icons.phone_outlined,
            hint: controller.isBank ? 'PK00 XXXX 0000 0000' : '300 1234567',
            keyboardType: controller.isBank ? TextInputType.text : TextInputType.phone,
            error: controller.accountError.value,
            onChanged: (_) => controller.accountError.value = null,
          ),
        ),
        const SizedBox(height: 16),
        const InfoBanner(text: 'Changes need OTP confirmation.', icon: Icons.verified_user_outlined),
      ],
    );
  }
}
