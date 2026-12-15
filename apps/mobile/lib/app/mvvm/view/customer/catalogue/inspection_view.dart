import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/catalogue/inspection_controller.dart';

/// C-35 Schedule Inspection.
class InspectionView extends GetView<InspectionController> {
  const InspectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Schedule inspection',
      subtitle: 'A professional will assess and quote on site',
      bottom: Obx(
        () => PrimaryButton(
          label: 'Confirm visit',
          icon: Icons.check_rounded,
          loading: controller.confirming.value,
          onTap: controller.confirm,
        ),
      ),
      body: [
        AmountPanel(
          label: 'Inspection visit fee',
          amount: controller.visitFee == 0 ? 'No visit fee' : Fmt.rs(controller.visitFee),
          caption: 'Shown before you confirm',
        ),
        const SectionTitle('Choose a time'),
        Obx(
          () => ChipGroup(
            options: InspectionController.slots,
            selected: {controller.slot.value},
            onTap: (i) => controller.slot.value = i,
          ),
        ),
        const SizedBox(height: 16),
        const InfoBanner(text: 'Fee rules are set by the admin team.', tone: Tone.orange),
      ],
    );
  }
}
