import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/requests/request_expired_controller.dart';

/// P-24 Request Expired.
class RequestExpiredView extends GetView<RequestExpiredController> {
  const RequestExpiredView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Request Expired',
      subtitle: 'This job is no longer available',
      onBack: controller.backToDashboard,
      bottom: ButtonPair(
        primary: PrimaryButton(label: 'Refresh requests', onTap: controller.refreshRequests),
        secondary: SecondaryButton(label: 'Back to dashboard', onTap: controller.backToDashboard),
      ),
      body: [
        const SizedBox(height: 12),
        const Center(child: IconTile(icon: Icons.schedule_rounded, tone: Tone.orange, soft: true, size: 92)),
        const SizedBox(height: 18),
        Text('Too late this time', textAlign: TextAlign.center, style: AppTextStyles.h3.copyWith(fontSize: 19)),
        const SizedBox(height: 8),
        const Text(
          'Another professional accepted this request, or it expired before you responded.',
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
        const SizedBox(height: 20),
        const InfoBanner(
          text: 'Tip: keep notifications on to respond within minutes.',
          icon: Icons.notifications_active_outlined,
        ),
      ],
    );
  }
}
