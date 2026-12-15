import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/support/legal_controller.dart';

/// C-54 Legal.
class LegalView extends GetView<LegalController> {
  const LegalView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Legal',
      subtitle: 'Version 1.0 · Updated Dec 2026',
      bottom: PrimaryButton(label: 'I have read this', icon: Icons.check_rounded, onTap: controller.markRead),
      body: [
        Obx(() {
          final i = controller.tab.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChipGroup(options: LegalController.tabs, selected: {i}, onTap: (t) => controller.tab.value = t),
              const SizedBox(height: 16),
              Container(
                constraints: const BoxConstraints(minHeight: 340),
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                decoration: BoxDecoration(
                  color: AppColors.field,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(LegalController.headings[i].toUpperCase(), style: AppTextStyles.label),
                    const SizedBox(height: 10),
                    Text(LegalController.texts[i], style: AppTextStyles.body.copyWith(color: AppColors.navy)),
                  ],
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}
