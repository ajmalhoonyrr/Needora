import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/catalogue/waitlist_controller.dart';

/// C-38 Coming Soon / Waitlist.
class WaitlistView extends GetView<WaitlistController> {
  const WaitlistView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Coming soon',
      subtitle: 'Not available in your area yet',
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Join waitlist',
            icon: Icons.notifications_none_rounded,
            loading: controller.joining.value,
            onTap: controller.join,
          ),
        ),
        secondary: SecondaryButton(label: 'Browse other services', onTap: controller.browseOther),
      ),
      body: [
        const Center(child: HaloIcon(icon: Icons.schedule_rounded, tone: Tone.orange, size: 72)),
        const SizedBox(height: 16),
        Text(
          '${controller.category.name} is coming to ${controller.city}',
          textAlign: TextAlign.center,
          style: AppTextStyles.h2,
        ),
        const SizedBox(height: 10),
        Text(
          'Join the waitlist and we will notify you when verified professionals are available.',
          textAlign: TextAlign.center,
          style: AppTextStyles.small.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 18),
        Obx(
          () => ToggleCard(
            rows: [
              ToggleRow(
                title: 'Notify me by SMS',
                subtitle: 'Instant alert when it launches',
                value: controller.bySms.value,
                onChanged: (v) => controller.bySms.value = v,
              ),
              ToggleRow(
                title: 'Notify me in the app',
                value: controller.inApp.value,
                onChanged: (v) => controller.inApp.value = v,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
