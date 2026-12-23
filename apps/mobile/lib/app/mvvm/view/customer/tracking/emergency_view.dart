import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/tracking/emergency_controller.dart';

/// C-52 Emergency help.
class EmergencyView extends GetView<EmergencyController> {
  const EmergencyView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Emergency help',
      subtitle: 'Get help fast if you feel unsafe',
      tone: HeaderTone.red,
      bottom: Obx(
        () => PrimaryButton(
          label: 'Send SOS alert',
          icon: Icons.sos_outlined,
          kind: ButtonKind.danger,
          loading: controller.sending.value,
          onTap: controller.sendSos,
        ),
      ),
      body: [
        _row('Call Rescue 1122', 'National emergency service', Icons.call_outlined, Tone.red, controller.callRescue),
        _row('Call Police 15', 'Report a safety threat', Icons.shield_outlined, Tone.red, controller.callPolice),
        _row('Alert Needora support', 'Sends a safety ticket to our team', Icons.support_agent_rounded, Tone.orange,
            controller.alertSupport),
        _row('Share live location', 'Send to a trusted contact', Icons.location_on_outlined, Tone.blue,
            controller.shareLocation),
      ],
    );
  }

  Widget _row(String title, String subtitle, IconData icon, Tone tone, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ListRowCard(title: title, subtitle: subtitle, icon: icon, tone: tone, onTap: onTap),
    );
  }
}
