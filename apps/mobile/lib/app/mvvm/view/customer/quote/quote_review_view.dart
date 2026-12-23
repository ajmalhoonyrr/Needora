import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/quote/quote_review_controller.dart';

/// C-21 Quote Review & Approval.
class QuoteReviewView extends GetView<QuoteReviewController> {
  const QuoteReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Review quote',
      subtitle: 'Quote from ${controller.proName}',
      body: [
        AmountPanel(label: 'Total quote', amount: Fmt.rs(controller.job.quoteTotal), caption: 'Valid for 24 hours'),
        const SizedBox(height: 14),
        DetailRows(rows: controller.rows, emphasizeLast: true),
        const SizedBox(height: 14),
        const InfoBanner(text: 'The total can only change if you approve a new quote.'),
      ],
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Approve quote',
            icon: Icons.check_rounded,
            loading: controller.approving.value,
            onTap: controller.approve,
          ),
        ),
        secondary: SecondaryButton(label: 'Request changes', onTap: controller.requestChanges),
      ),
    );
  }
}
