import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/apply/pricing_controller.dart';
import 'widgets/apply_steps.dart';

/// P-06 Availability & Pricing (step 5 of 6).
class PricingView extends GetView<PricingController> {
  const PricingView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Availability & Pricing',
      subtitle: 'Step 5 of 6 · Hours and rates',
      bottom: PrimaryButton(label: 'Save & continue', onTap: controller.saveAndContinue),
      body: [
        const ApplySteps(current: 4),
        Obx(() => _dayCard('Mon - Fri', controller.weekdayHours.value, controller.weekdays)),
        Obx(() => _dayCard('Saturday', '10:00 AM - 4:00 PM', controller.saturday)),
        Obx(() => _dayCard('Sunday', '10:00 AM - 2:00 PM', controller.sunday)),
        const SizedBox(height: 4),
        Obx(
          () => LabeledField(
            label: 'Visit / inspection fee (Rs)',
            controller: controller.feeCtrl,
            icon: Icons.account_balance_wallet_outlined,
            keyboardType: TextInputType.number,
            error: controller.feeError.value,
            onChanged: (_) => controller.feeError.value = null,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: 'Starting hourly rate (Rs)',
            controller: controller.rateCtrl,
            icon: Icons.account_balance_wallet_outlined,
            keyboardType: TextInputType.number,
            error: controller.rateError.value,
            onChanged: (_) => controller.rateError.value = null,
          ),
        ),
        const SizedBox(height: 16),
        const InfoBanner(
          text: 'Proposed rates. Final fee rules are confirmed by Needora.',
          tone: Tone.orange,
          icon: Icons.info_outline_rounded,
        ),
      ],
    );
  }

  Widget _dayCard(String day, String hours, RxBool on) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NCard(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
        child: ToggleRow(
          title: day,
          subtitle: on.value ? hours : 'Off',
          value: on.value,
          activeColor: AppColors.green,
          onChanged: (v) => on.value = v,
        ),
      ),
    );
  }
}
