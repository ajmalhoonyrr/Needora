import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/catalogue/service_detail_controller.dart';

/// C-33 Service Detail & Direct Booking.
class ServiceDetailView extends GetView<ServiceDetailController> {
  const ServiceDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: controller.title,
      subtitle: controller.subtitle,
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Book now',
            icon: Icons.check_rounded,
            loading: controller.booking.value,
            onTap: controller.book,
          ),
        ),
        secondary: SecondaryButton(
          label: 'Ask a question',
          icon: Icons.chat_bubble_outline_rounded,
          onTap: controller.askQuestion,
        ),
      ),
      body: [
        // The photo already carries the "Most booked this week" chip.
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.asset(
            AppImages.cleaning,
            height: 144,
            width: double.infinity,
            fit: BoxFit.cover,
            // keep the left side so the "Most booked" chip in the photo is not cut
            alignment: Alignment.centerLeft,
          ),
        ),
        const SizedBox(height: 14),
        NField(
          label: controller.sizeLabel,
          icon: Icons.home_outlined,
          controller: controller.sizeController,
          readOnly: true,
          onTap: controller.pickSize,
        ),
        const SizedBox(height: 14),
        NField(
          label: 'Preferred date',
          icon: Icons.calendar_today_outlined,
          controller: controller.dateController,
          readOnly: true,
          onTap: () => controller.pickDate(context),
        ),
        const SizedBox(height: 14),
        Obx(() => DetailRows(rows: controller.priceRows, emphasizeLast: true)),
      ],
    );
  }
}
