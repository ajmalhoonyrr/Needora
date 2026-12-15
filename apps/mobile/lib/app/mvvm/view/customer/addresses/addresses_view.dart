import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/customer/addresses/addresses_controller.dart';

/// C-36 My addresses.
class AddressesView extends GetView<AddressesController> {
  const AddressesView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'My addresses',
      subtitle: 'Choose where the professional should come',
      bottom: PrimaryButton(label: 'Add new address', icon: Icons.add_rounded, onTap: controller.addNew),
      body: [
        Obx(() {
          final list = controller.addresses;
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.location_off_outlined,
              title: 'No saved addresses',
              message: 'Add your home or office so professionals know where to come.',
            );
          }
          return Column(children: [for (final a in list) _card(a)]);
        }),
      ],
    );
  }

  Widget _card(Address a) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ListRowCard(
        title: a.label,
        subtitle: a.full,
        icon: a.icon,
        tone: a.tone,
        trailing: a.isDefault ? const StatusPill('Default') : null,
        onTap: () => controller.edit(a),
      ),
    );
  }
}
