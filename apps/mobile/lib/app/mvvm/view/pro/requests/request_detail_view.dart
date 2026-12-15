import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/requests/request_detail_controller.dart';

/// P-11 Request Detail.
class RequestDetailView extends GetView<RequestDetailController> {
  const RequestDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.req.value == null) {
        return const NPage(title: 'Request', subtitle: 'Loading...', body: [Center(child: CircularProgressIndicator())]);
      }
      return _page();
    });
  }

  Widget _page() {
    final r = controller.request;
    return NPage(
      title: r.title,
      subtitle: r.km > 0 ? 'Request · ${r.area} · ${r.km} km' : 'Request · ${r.area}',
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Accept job',
            icon: Icons.check_rounded,
            kind: ButtonKind.success,
            loading: controller.accepting.value,
            onTap: controller.accept,
          ),
        ),
        secondary: SecondaryButton(label: 'Decline', onTap: controller.decline),
      ),
      body: [
        if (controller.photo != null) ...[
          PhotoBanner(image: controller.photo!, chip: 'Customer photo', chipIcon: Icons.photo_camera_outlined, height: 150),
          const SizedBox(height: 14),
        ],
        DetailRows(rows: controller.rows, emphasizeLast: true, compact: true),
        const SizedBox(height: 16),
        const Text('CUSTOMER DESCRIPTION', style: AppTextStyles.label),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            r.description.isEmpty ? 'No description added by the customer.' : r.description,
            style: AppTextStyles.body.copyWith(color: AppColors.navy),
          ),
        ),
        const SizedBox(height: 14),
        Obx(
          () => InfoBanner(
            text: 'Accept within ${controller.countdown} minutes before it expires.',
            icon: Icons.schedule_rounded,
          ),
        ),
      ],
    );
  }
}
