import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/active_job/completion_controller.dart';

/// P-16 Complete & Collect.
class CompletionView extends GetView<CompletionController> {
  const CompletionView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Complete & Collect',
      subtitle: 'Finish the job and record payment',
      bottom: Obx(
        () => PrimaryButton(
          label: controller.buttonLabel,
          icon: Icons.check_rounded,
          kind: ButtonKind.success,
          loading: controller.submitting.value,
          onTap: controller.waiting || controller.closed ? null : controller.submit,
        ),
      ),
      body: [
        Obx(() => DetailRows(rows: controller.rows, emphasizeLast: true, compact: true)),
        const SizedBox(height: 14),
        Obx(
          () => Column(
            children: [
              OptionCard(
                title: 'Cash received',
                subtitle: 'Collect from customer',
                icon: Icons.payments_outlined,
                tone: Tone.green,
                softIcon: true,
                selected: !controller.payingOnline && !controller.paidOnline,
                onTap: () {},
              ),
              OptionCard(
                title: 'Paid online',
                subtitle: controller.onlineText,
                icon: Icons.credit_card_outlined,
                softIcon: true,
                selected: controller.payingOnline || controller.paidOnline,
                onTap: controller.onlineInfo,
              ),
            ],
          ),
        ),
        Obx(
          () => InfoBanner(
            text: controller.waiting
                ? 'Waiting for the customer to confirm the work. This screen updates by itself.'
                : 'The ${Fmt.rs(controller.visitFee)} visit fee is part of the bill.',
            tone: Tone.orange,
            icon: Icons.info_outline_rounded,
          ),
        ),
      ],
    );
  }
}
