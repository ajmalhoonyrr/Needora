import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/tracking/cancel_request_controller.dart';

/// C-40 Cancel request.
class CancelRequestView extends GetView<CancelRequestController> {
  const CancelRequestView({super.key});

  @override
  Widget build(BuildContext context) {
    const reasons = CancelRequestController.reasons;
    return NPage(
      title: 'Cancel request?',
      subtitle: 'Tell us why so we can improve',
      tone: HeaderTone.red,
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Cancel request',
            icon: Icons.close_rounded,
            kind: ButtonKind.danger,
            loading: controller.cancelling.value,
            onTap: controller.cancelRequest,
          ),
        ),
        secondary: SecondaryButton(label: 'Keep request', onTap: controller.keepRequest),
      ),
      body: [
        Obx(
          () => Column(
            children: [
              for (var i = 0; i < reasons.length; i++)
                OptionCard(
                  title: reasons[i],
                  subtitle: i == reasons.length - 1 ? controller.otherDetail.value : null,
                  selected: controller.reason.value == i,
                  onTap: () => controller.pickReason(i),
                ),
            ],
          ),
        ),
        const InfoBanner(text: 'Fees may apply if the professional is already on the way.', tone: Tone.orange),
      ],
    );
  }
}
