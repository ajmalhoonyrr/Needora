import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/quote_changes/quote_changes_controller.dart';

/// C-41 Request changes.
class QuoteChangesView extends GetView<QuoteChangesController> {
  const QuoteChangesView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Request changes',
      subtitle: 'Ask the professional to revise the quote',
      bottom: Obx(
        () => PrimaryButton(
          label: 'Send to professional',
          icon: Icons.send_rounded,
          loading: controller.sending.value,
          onTap: controller.send,
        ),
      ),
      body: [
        DetailRows(rows: controller.rows),
        const SectionTitle('What should change?'),
        Obx(
          () => ChipGroup(
            options: QuoteChangesController.topics,
            selected: controller.picked.toSet(),
            onTap: controller.toggle,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => NoteBox(
            label: 'Your message',
            controller: controller.message,
            hint: 'Could the parts cost be lowered or itemised?',
            error: controller.messageError.value,
            onChanged: (_) => controller.messageError.value = null,
            maxLength: 500,
          ),
        ),
      ],
    );
  }
}
