import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/common/chat/chat_controller.dart';

/// C-20 In-Job Chat (shared with the Pro app).
class ChatView extends GetView<ChatController> {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: controller.name,
      subtitle: controller.subtitle,
      scrollable: false,
      bodyPadding: EdgeInsets.zero,
      body: [
        Expanded(
          child: Obx(
            () => controller.messages.isEmpty
                ? const SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'No messages yet',
                      message: 'Say hello. Messages stay inside Needora, your number is never shared.',
                    ),
                  )
                : ListView.builder(
              controller: controller.scroll,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              itemCount: controller.messages.length,
              itemBuilder: (_, i) => _bubble(controller.messages[i]),
            ),
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 54,
                    padding: const EdgeInsets.only(left: 18, right: 6),
                    decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(27)),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controller.input,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => controller.send(),
                            style: AppTextStyles.body.copyWith(color: AppColors.navy),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Type a message...',
                              hintStyle: AppTextStyles.body.copyWith(color: AppColors.muted),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Attach photo',
                          onPressed: controller.attachPhoto,
                          icon: const Icon(Icons.photo_camera_outlined, color: AppColors.slate),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Obx(
                  () => Material(
                    color: controller.canSend.value ? AppColors.blue : AppColors.blue.withValues(alpha: 0.5),
                    shape: const CircleBorder(),
                    elevation: controller.canSend.value ? 4 : 0,
                    shadowColor: AppColors.blue.withValues(alpha: 0.4),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: controller.canSend.value ? controller.send : null,
                      child: const SizedBox(
                          width: 54, height: 54, child: Icon(Icons.arrow_forward_rounded, color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _bubble(ChatMessage m) {
    return Align(
      alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          decoration: BoxDecoration(
            color: m.mine ? AppColors.blue : const Color(0xFFF1F4F8),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (m.image != null) ...[
                GestureDetector(
                  onTap: () => controller.openAttachment(m),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AppImage(m.image!, height: 120, width: 240),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (m.text.isNotEmpty) ...[
                Text(m.text, style: AppTextStyles.body.copyWith(color: m.mine ? Colors.white : AppColors.navy)),
                const SizedBox(height: 4),
              ],
              Text(m.time,
                  style: AppTextStyles.caption.copyWith(color: m.mine ? Colors.white.withValues(alpha: 0.75) : AppColors.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
