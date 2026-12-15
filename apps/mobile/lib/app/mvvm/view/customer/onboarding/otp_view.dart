import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/onboarding/otp_controller.dart';

/// C-04 OTP Verification.
class OtpView extends GetView<OtpController> {
  const OtpView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Verify your number',
      subtitle: 'Enter the 4-digit code sent to +92 ${controller.phone}',
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Verify and continue',
            icon: Icons.check_rounded,
            loading: controller.verifying.value,
            onTap: controller.isComplete ? controller.verify : null,
          ),
        ),
        secondary: SecondaryButton(label: 'Change number', onTap: controller.changeNumber),
      ),
      body: [
        Center(child: Text('ENTER 4-DIGIT CODE', style: AppTextStyles.label)),
        const SizedBox(height: 14),
        _codeBoxes(),
        Obx(() {
          final error = controller.error.value;
          return error == null ? const SizedBox.shrink() : Center(child: FieldError(error));
        }),
        const SizedBox(height: 10),
        _resendRow(),
        const SizedBox(height: 14),
        const InfoBanner(
          text: 'For your security, never share this code with anyone.',
          tone: Tone.green,
          icon: Icons.lock_outline_rounded,
        ),
      ],
    );
  }

  /// One hidden text field drives the four boxes, so typing moves to the
  /// next box on its own and backspace goes back.
  Widget _codeBoxes() {
    return GestureDetector(
      onTap: controller.focusBoxes,
      child: Stack(
        children: [
          Opacity(
            opacity: 0,
            child: SizedBox(
              height: 80,
              child: TextField(
                controller: controller.codeController,
                focusNode: controller.focusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                showCursor: false,
                onChanged: (v) => controller.onCodeChanged(v.replaceAll(RegExp(r'\D'), '')),
                decoration: const InputDecoration(counterText: '', border: InputBorder.none),
              ),
            ),
          ),
          Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var i = 0; i < 4; i++)
                  Flexible(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: _box(i))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(int i) {
    final code = controller.code.value;
    final filled = i < code.length;
    final current = i == code.length;
    final active = filled || current;
    return Container(
      width: 72,
      height: 76,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? AppColors.blueTint.withValues(alpha: 0.6) : (current ? AppColors.white : AppColors.field),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: active ? AppColors.blue : AppColors.border, width: active ? 1.8 : 1.2),
      ),
      child: filled
          ? Text(code[i], style: AppTextStyles.h1.copyWith(color: AppColors.blue))
          : current
              ? Container(width: 2, height: 26, color: AppColors.navy)
              : null,
    );
  }

  Widget _resendRow() {
    return Obx(() {
      final seconds = controller.secondsLeft.value;
      return Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('Did not receive the code? ', style: AppTextStyles.small),
          if (seconds > 0)
            Text('Resend in ${Fmt.clock(seconds)}',
                style: AppTextStyles.small.copyWith(color: AppColors.blue, fontWeight: FontWeight.w600))
          else
            LinkText('Resend code', onTap: controller.resend, size: 13),
        ],
      );
    });
  }
}
