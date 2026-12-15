import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/support/new_ticket_controller.dart';

/// C-50 Contact support.
class NewTicketView extends GetView<NewTicketController> {
  const NewTicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return NPage(
      title: 'Contact support',
      subtitle: 'Tell us what went wrong',
      bottom: Obx(
        () => PrimaryButton(label: 'Submit ticket', icon: Icons.send_rounded, loading: c.submitting.value, onTap: c.submit),
      ),
      body: [
        Obx(
          () => ChipGroup(
            options: NewTicketController.categories,
            selected: {c.category.value},
            onTap: (i) => c.category.value = i,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => NField(
            label: 'Subject',
            controller: c.subject,
            icon: Icons.short_text_rounded,
            hint: 'Payment not reflected',
            error: c.subjectError.value,
            onChanged: (_) => c.subjectError.value = null,
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => NoteBox(
            label: 'Describe the issue',
            controller: c.details,
            hint: 'I paid by card but the job still shows unpaid.',
            error: c.detailsError.value,
            onChanged: (_) => c.detailsError.value = null,
            maxLength: 1000,
          ),
        ),
        const SizedBox(height: 14),
        Obx(() {
          final shots = c.screenshots.toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListRowCard(
                title: 'Attach screenshot',
                subtitle: shots.isEmpty
                    ? 'Optional, up to ${NewTicketController.maxFiles} files'
                    : '${shots.length} of ${NewTicketController.maxFiles} files attached',
                icon: Icons.add_photo_alternate_outlined,
                onTap: c.attach,
              ),
              if (shots.isNotEmpty) ...[
                const SizedBox(height: 12),
                PhotoGrid(
                  images: shots,
                  max: NewTicketController.maxFiles,
                  height: 90,
                  onAdd: c.attach,
                  onRemove: c.removeScreenshot,
                ),
              ],
            ],
          );
        }),
      ],
    );
  }
}
