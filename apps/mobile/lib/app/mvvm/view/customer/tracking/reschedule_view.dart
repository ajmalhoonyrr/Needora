import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/tracking/reschedule_controller.dart';

/// C-39 Reschedule visit.
class RescheduleView extends GetView<RescheduleController> {
  const RescheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Reschedule visit',
      subtitle: 'Choose a new time that suits you',
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Confirm new time',
            icon: Icons.check_rounded,
            loading: controller.saving.value,
            onTap: controller.confirm,
          ),
        ),
        secondary: SecondaryButton(label: 'Keep current time', onTap: controller.keepCurrent),
      ),
      body: [
        DetailRows(rows: [
          ('Current time', controller.job.when),
          ('Professional', controller.proName),
        ]),
        const SectionTitle('New time'),
        Obx(
          () => ChipGroup(
            options: RescheduleController.slots,
            selected: {controller.slot.value},
            onTap: (i) => controller.slot.value = i,
          ),
        ),
        const SizedBox(height: 16),
        const InfoBanner(text: 'The professional will be asked to confirm the new time.'),
      ],
    );
  }
}
