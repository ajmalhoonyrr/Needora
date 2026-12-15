import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/addresses/address_edit_controller.dart';

/// C-37 Add address (also used to edit one).
class AddressEditView extends GetView<AddressEditController> {
  const AddressEditView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return NPage(
      title: c.isEdit ? 'Edit address' : 'Add address',
      subtitle: 'Pin the exact spot on the map',
      bottom: Obx(
        () => PrimaryButton(label: 'Save address', icon: Icons.check_rounded, loading: c.saving.value, onTap: c.save),
      ),
      body: [
        const MapPreview(mode: MapMode.pin, chip: 'Drag to adjust', height: 150),
        const SizedBox(height: 8),
        Obx(
          () => Align(
            alignment: Alignment.centerLeft,
            child: LinkText(
              controller.locating.value ? 'Finding your location...' : 'Use my current location',
              onTap: controller.locating.value ? null : controller.useCurrentLocation,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Obx(
          () => NField(
            label: 'Label',
            controller: c.label,
            icon: Icons.home_outlined,
            hint: 'Home, Office ...',
            textCapitalization: TextCapitalization.words,
            error: c.labelError.value,
            onChanged: (_) => c.labelError.value = null,
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => NField(
            label: 'House and street',
            controller: c.line,
            icon: Icons.location_on_outlined,
            hint: 'House 12, Street 4',
            error: c.lineError.value,
            onChanged: (_) => c.lineError.value = null,
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => NField(
            label: 'Area and city',
            controller: c.area,
            icon: Icons.location_on_outlined,
            hint: 'Farid Town, Sahiwal',
            error: c.areaError.value,
            onChanged: (_) => c.areaError.value = null,
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => ToggleCard(rows: [
            ToggleRow(
              title: 'Set as default address',
              subtitle: 'Used for new requests',
              value: c.isDefault.value,
              onChanged: c.onDefaultChanged,
            ),
          ]),
        ),
        if (c.isEdit) ...[
          const SizedBox(height: 14),
          Center(child: LinkText('Remove this address', onTap: c.delete)),
        ],
      ],
    );
  }
}
