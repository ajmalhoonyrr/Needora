import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/auth/welcome_controller.dart';

/// P-01 Welcome, Professional.
class ProWelcomeView extends GetView<ProWelcomeController> {
  const ProWelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // Opened straight from the splash mode sheet there is nothing to pop,
    // so back takes the user to the splash to pick the customer side.
    final canPop = Navigator.of(context).canPop();
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.switchSide();
      },
      child: _page(canPop),
    );
  }

  Widget _page(bool canPop) {
    return NPage(
      title: 'Welcome, Professional',
      subtitle: 'Earn on your own schedule with Needora',
      onBack: canPop ? null : controller.switchSide,
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Sign in with OTP',
            icon: Icons.login_rounded,
            loading: controller.busy.value,
            onTap: controller.signInWithOtp,
          ),
        ),
        secondary: SecondaryButton(label: 'Apply as a professional', onTap: controller.apply),
      ),
      body: [
        Obx(
          () => ChipGroup(
            options: const ['English', 'اردو'],
            selected: {controller.language.value == 'English' ? 0 : 1},
            onTap: controller.setLanguage,
          ),
        ),
        const SizedBox(height: 16),
        const InfoBanner(text: 'Only verified professionals receive job requests.', icon: Icons.verified_user_outlined),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: 'Mobile number',
            controller: controller.phoneCtrl,
            icon: Icons.phone_outlined,
            hint: '+92 300 1234567',
            keyboardType: TextInputType.phone,
            error: controller.phoneError.value,
            onChanged: controller.onPhoneChanged,
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: controller.signInWithPassword,
            child: Text('Sign in with password',
                style: AppTextStyles.small.copyWith(color: AppColors.blue, fontWeight: FontWeight.w600)),
          ),
        ),
        const SectionTitle('Why join Needora', top: 4),
        _reason(Icons.verified_user_outlined, Tone.green, 'Verified, trusted jobs', 'Customers are checked and payments protected'),
        _reason(Icons.schedule_rounded, Tone.blue, 'Pick your area and hours', 'Work when and where you choose'),
        _reason(Icons.account_balance_wallet_outlined, Tone.teal, 'Transparent payouts', 'See every fee and earning clearly'),
      ],
    );
  }

  Widget _reason(IconData icon, Tone tone, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListRowCard(title: title, subtitle: subtitle, icon: icon, tone: tone, softIcon: true),
    );
  }
}
