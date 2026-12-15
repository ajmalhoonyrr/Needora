import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/onboarding/phone_controller.dart';

/// C-03 Phone Number Entry.
class PhoneView extends GetView<PhoneController> {
  const PhoneView({super.key});

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.backToStart();
      },
      child: _page(canPop),
    );
  }

  Widget _page(bool canPop) {
    return NPage(
      title: 'Enter your phone number',
      subtitle: 'We will text you a code to verify it',
      onBack: canPop ? null : controller.backToStart,
      // a tap on the disabled button explains what is missing
      bottom: GestureDetector(
        onTap: controller.explainDisabled,
        child: Obx(
          () => PrimaryButton(
            label: 'Send OTP',
            icon: Icons.arrow_forward_rounded,
            loading: controller.sending.value,
            onTap: controller.isValid ? controller.sendOtp : null,
          ),
        ),
      ),
      body: [
        _introCard(),
        const SizedBox(height: 18),
        Text('MOBILE NUMBER', style: AppTextStyles.label),
        const SizedBox(height: 8),
        _phoneRow(),
        const SizedBox(height: 14),
        const InfoBanner(
          text: 'A 4-digit code will be sent by SMS to verify your number.',
          icon: Icons.chat_bubble_outline_rounded,
        ),
        Center(
          child: TextButton(
            onPressed: controller.signInWithPassword,
            child: Text('Have a password? Sign in with password',
                style: AppTextStyles.small.copyWith(color: AppColors.blue, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: controller.openTerms,
          child: Text(
            'By continuing, you agree to our Terms of Service and Privacy Policy',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ),
      ],
    );
  }

  Widget _introCard() {
    return NCard(
      color: const Color(0xFFF7FAFF),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconTile(icon: Icons.phone_outlined, size: 54),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('One-time code sign-in', style: AppTextStyles.h3.copyWith(fontSize: 16)),
                const SizedBox(height: 4),
                Text('We will text you a 4-digit code. A password works too if you set one.', style: AppTextStyles.small),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _phoneRow() {
    return Obx(() {
      final error = controller.error;
      final valid = controller.isValid;
      final borderColor = error != null ? AppColors.error : (valid ? AppColors.blue : AppColors.border);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 62,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.field,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Text('PK', style: AppTextStyles.small.copyWith(color: AppColors.slate)),
                    const SizedBox(width: 8),
                    Text('+92', style: AppTextStyles.bodyStrong.copyWith(fontSize: 16)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 62,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor, width: valid || error != null ? 1.8 : 1.2),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller.phoneController,
                          keyboardType: TextInputType.phone,
                          inputFormatters: controller.formatters,
                          onChanged: (v) => controller.phone.value = v,
                          style: AppTextStyles.bodyStrong.copyWith(fontSize: 17, fontWeight: FontWeight.w500),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            hintText: '300 1234567',
                            hintStyle: AppTextStyles.body.copyWith(color: AppColors.muted, fontSize: 17),
                          ),
                        ),
                      ),
                      if (valid) const Icon(Icons.check_rounded, color: AppColors.green),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (error != null) FieldError(error),
        ],
      );
    });
  }
}
