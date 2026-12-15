import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/request/brief_controller.dart';

/// C-15 Review Request.
class BriefView extends GetView<BriefController> {
  const BriefView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Review your request',
      subtitle: 'Confirm details and choose a time',
      bottom: ButtonPair(
        primary: Obx(() => PrimaryButton(
              label: 'Find professionals',
              icon: Icons.search_rounded,
              loading: controller.creating.value,
              onTap: controller.findProfessionals,
            )),
        secondary: SecondaryButton(label: 'Save as draft', onTap: controller.saveDraft),
      ),
      body: [
        DetailRows(rows: controller.rows, emphasizeLast: true),
        const SectionTitle('Preferred visit time'),
        Obx(
          () => ChipGroup(
            options: controller.chipLabels,
            selected: {controller.slot.value},
            onTap: controller.onChip,
          ),
        ),
        const SizedBox(height: 16),
        const InfoBanner(text: 'Visit fee is shown before you confirm. No hidden charges.', tone: Tone.green),
      ],
    );
  }
}
