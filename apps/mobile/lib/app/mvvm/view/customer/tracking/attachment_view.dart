import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/tracking/attachment_controller.dart';

/// C-45 Chat attachment viewer.
class AttachmentView extends GetView<AttachmentController> {
  const AttachmentView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Attachment',
      subtitle: 'Shared in chat by ${controller.sender}',
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Save to device',
            icon: Icons.download_rounded,
            loading: controller.saving.value,
            onTap: controller.save,
          ),
        ),
        secondary: SecondaryButton(
          label: 'Back to chat',
          icon: Icons.chat_bubble_outline_rounded,
          onTap: controller.backToChat,
        ),
      ),
      body: [
        PhotoBanner(image: controller.image, chip: controller.fileName, height: 280),
        const SizedBox(height: 14),
        DetailRows(rows: [
          ('Sent by', controller.sender),
          ('Time', controller.time),
          ('Size', '1.2 MB'),
        ]),
      ],
    );
  }
}
