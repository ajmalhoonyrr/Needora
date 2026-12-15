import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/active_job/change_order_controller.dart';

/// P-29 Change Order.
class ChangeOrderView extends GetView<ChangeOrderController> {
  const ChangeOrderView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Change Order',
      subtitle: 'Extra work found on site',
      bottom: Obx(
        () => PrimaryButton(
          label: 'Send for approval',
          icon: Icons.send_outlined,
          loading: controller.sending.value,
          onTap: controller.send,
        ),
      ),
      body: [
        Obx(
          () => LabeledField(
            label: 'Additional work',
            controller: controller.workCtrl,
            icon: Icons.build_outlined,
            hint: 'e.g. Replace damaged pipe section',
            error: controller.workError.value,
            onChanged: (_) => controller.workError.value = null,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => LabeledField(
            label: 'Extra cost (Rs)',
            controller: controller.costCtrl,
            icon: Icons.account_balance_wallet_outlined,
            hint: 'Rs 0',
            keyboardType: TextInputType.number,
            error: controller.costError.value,
            onChanged: (_) => controller.costError.value = null,
          ),
        ),
        const SectionTitle('Evidence', top: 18),
        Obx(
          () => PhotoGrid(
            images: controller.photos.toList(),
            onAdd: controller.addPhoto,
            onRemove: controller.removePhoto,
            columns: 2,
            max: 4,
          ),
        ),
        const SizedBox(height: 14),
        const InfoBanner(text: 'Customer must approve before extra work begins.', icon: Icons.info_outline_rounded),
      ],
    );
  }
}
