import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/request/ai_processing_controller.dart';
import 'widgets/light_sheet_page.dart';

/// C-11 AI Processing.
class AiProcessingView extends GetView<AiProcessingController> {
  const AiProcessingView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.cancel();
      },
      child: LightSheetPage(
        title: 'Analysing your report',
        subtitle: 'Our AI is reviewing your description and photos.',
        bottom: SecondaryButton(label: 'Cancel', onTap: controller.cancel),
        children: [
          Center(child: _halo()),
          const SizedBox(height: 22),
          Obx(() => StepTimeline(steps: controller.steps, card: false)),
          const SizedBox(height: 8),
          const InfoBanner(text: 'This usually takes less than a minute.', icon: Icons.schedule_rounded),
        ],
      ),
    );
  }

  Widget _halo() {
    return Container(
      width: 180,
      height: 180,
      alignment: Alignment.center,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFEFF5FF)),
      child: Container(
        width: 136,
        height: 136,
        alignment: Alignment.center,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFDCE9FF)),
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0E7BC8), Color(0xFF22C55E)],
            ),
            boxShadow: [BoxShadow(color: AppColors.blue.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 40),
        ),
      ),
    );
  }
}
