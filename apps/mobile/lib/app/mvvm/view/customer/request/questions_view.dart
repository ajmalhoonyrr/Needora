import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/request/questions_controller.dart';

/// C-12 AI Follow-up Questions.
class QuestionsView extends GetView<QuestionsController> {
  const QuestionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'A few quick questions',
      subtitle: 'This helps us match the right professional',
      trailing: const HeaderPill('2 of 3'),
      bottom: GestureDetector(
        onTap: controller.explainDisabled,
        child: Obx(
          () => PrimaryButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onTap: controller.allAnswered ? controller.submit : null,
          ),
        ),
      ),
      body: [
        for (var q = 0; q < controller.questions.length; q++) ...[
          Text(controller.questions[q].text, style: AppTextStyles.h3),
          const SizedBox(height: 12),
          Obx(
            () => ChipGroup(
              options: controller.questions[q].options,
              selected: {controller.answers[q]},
              onTap: (i) => controller.choose(q, i),
            ),
          ),
          const SizedBox(height: 20),
        ],
        NoteBox(
          label: 'Anything else? (optional)',
          controller: controller.noteController,
          hint: 'Water drips from the joint under the kitchen sink...',
          maxLength: 300,
        ),
      ],
    );
  }
}
