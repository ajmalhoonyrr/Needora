import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/apply/skills_controller.dart';
import 'widgets/apply_steps.dart';

/// P-03 Categories & Skills (step 2 of 6).
class SkillsView extends GetView<SkillsController> {
  const SkillsView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Categories & Skills',
      subtitle: 'Step 2 of 6 · What work do you do?',
      bottom: Obx(
        () => PrimaryButton(label: 'Save & continue', loading: controller.saving.value, onTap: controller.saveAndContinue),
      ),
      body: [
        const ApplySteps(current: 1),
        const SectionTitle('Service categories', top: 0),
        Obx(
          () => ChipGroup(
            options: controller.allCategories,
            selected: controller.selectedCategories,
            onTap: controller.toggleCategory,
          ),
        ),
        const SectionTitle('Skills', top: 16),
        Obx(
          () => controller.allSkills.isEmpty
              ? const Text('Pick a category first', style: AppTextStyles.small)
              : ChipGroup(
                  options: controller.allSkills,
                  selected: controller.selectedSkills,
                  onTap: controller.toggleSkill,
                ),
        ),
        const SectionTitle('Years of experience', top: 16),
        Obx(
          () => ChipGroup(
            options: SkillsController.experience,
            selected: {controller.experienceIndex},
            onTap: controller.setExperience,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: 'Short bio',
            controller: controller.bioCtrl,
            hint: 'Tell customers about your experience',
            maxLines: 3,
            error: controller.bioError.value,
            onChanged: (_) => controller.bioError.value = null,
          ),
        ),
      ],
    );
  }
}
