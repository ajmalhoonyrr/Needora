import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/apply/payout_controller.dart';
import 'widgets/apply_steps.dart';

/// P-07 Payout & Agreement (step 6 of 6).
class PayoutSetupView extends GetView<PayoutSetupController> {
  const PayoutSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Payout & Agreement',
      subtitle: 'Step 6 of 6 · Get paid securely',
      bottom: Obx(
        () => PrimaryButton(
          label: 'Submit application',
          icon: Icons.check_rounded,
          loading: controller.submitting.value,
          onTap: controller.agreed.value ? controller.submit : null,
        ),
      ),
      body: [
        const ApplySteps(current: 5),
        Obx(
          () => Column(
            children: [
              OptionCard(
                title: 'Bank account',
                subtitle: 'Direct to your account',
                icon: Icons.credit_card_outlined,
                softIcon: true,
                selected: controller.method.value == 0,
                onTap: () => controller.setMethod(0),
              ),
              OptionCard(
                title: 'Mobile wallet',
                subtitle: 'JazzCash or Easypaisa',
                icon: Icons.phone_outlined,
                tone: Tone.green,
                softIcon: true,
                selected: controller.method.value == 1,
                onTap: () => controller.setMethod(1),
              ),
            ],
          ),
        ),
        Obx(
          () => LabeledField(
            label: 'Account title',
            controller: controller.titleCtrl,
            icon: Icons.person_outline_rounded,
            hint: 'Name on the account',
            error: controller.titleError.value,
            onChanged: (_) => controller.titleError.value = null,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: controller.isBank ? 'IBAN / Account no.' : 'Wallet mobile number',
            controller: controller.accountCtrl,
            icon: controller.isBank ? Icons.credit_card_outlined : Icons.phone_outlined,
            hint: controller.isBank ? 'PK00 XXXX 0000 0000' : '300 1234567',
            keyboardType: controller.isBank ? TextInputType.text : TextInputType.phone,
            error: controller.accountError.value,
            onChanged: (_) => controller.accountError.value = null,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => NCard(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
            child: ToggleRow(
              title: 'I accept the Professional Agreement',
              subtitle: 'Terms, conduct and fee policy',
              value: controller.agreed.value,
              activeColor: AppColors.green,
              onChanged: (v) => controller.agreed.value = v,
            ),
          ),
        ),
        Obx(
          () => controller.agreed.value
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 12, left: 4),
                  child: Text(
                    'Accept the agreement to submit your application.',
                    style: AppTextStyles.small.copyWith(color: AppColors.muted),
                  ),
                ),
        ),
      ],
    );
  }
}
