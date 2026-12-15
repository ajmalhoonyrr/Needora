import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/profile/availability_controller.dart';
import '../account/widgets/pro_tiles.dart';

/// P-20 Availability & Schedule.
class AvailabilityView extends GetView<AvailabilityController> {
  const AvailabilityView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Availability',
      subtitle: 'Set your working hours',
      bottom: PrimaryButton(label: 'Add time off', icon: Icons.calendar_today_outlined, onTap: controller.addTimeOff),
      body: [
        Obx(
          () => ToggleTile(
            title: 'Accepting new jobs',
            subtitle: controller.accepting.value ? 'You are visible to customers' : 'You are hidden from customers',
            value: controller.accepting.value,
            onChanged: controller.setAccepting,
          ),
        ),
        Obx(
          () => ToggleTile(
            title: 'Weekdays',
            subtitle: controller.weekdays.value ? controller.weekdayHours.value : 'Off',
            value: controller.weekdays.value,
            onChanged: controller.setWeekdays,
            onTap: controller.pickWeekdayHours,
          ),
        ),
        Obx(
          () => ToggleTile(
            title: 'Weekend',
            subtitle: controller.weekend.value ? AvailabilityController.weekendHours : 'Off',
            value: controller.weekend.value,
            onChanged: controller.setWeekend,
          ),
        ),
        const SectionTitle('Time off', top: 4),
        Obx(() {
          if (controller.timeOff.isEmpty) {
            return const EmptyState(
              icon: Icons.event_available_outlined,
              title: 'No time off planned',
              message: 'Add days when you cannot take jobs.',
            );
          }
          return Column(
            children: [
              for (final t in controller.timeOff)
                RowTile(
                  title: t.title,
                  subtitle: t.dates,
                  icon: Icons.calendar_today_outlined,
                  tone: Tone.orange,
                  trailing: const TrailText('Edit'),
                  onTap: () => controller.editTimeOff(t),
                ),
            ],
          );
        }),
      ],
    );
  }
}
