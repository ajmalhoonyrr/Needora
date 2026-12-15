import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/payment/receipt_controller.dart';

/// C-44 Receipt.
class ReceiptView extends GetView<ReceiptController> {
  const ReceiptView({super.key});

  @override
  Widget build(BuildContext context) {
    final record = controller.record;
    return NPage(
      title: 'Receipt',
      subtitle: 'Payment confirmation',
      bottom: ButtonPair(
        primary: Obx(
          () => controller.rated
              ? PrimaryButton(label: 'View job record', icon: Icons.receipt_long_outlined, onTap: controller.openRecord)
              : PrimaryButton(label: 'Rate your experience', icon: Icons.star_outline_rounded, onTap: controller.rate),
        ),
        secondary: Obx(
          () => SecondaryButton(
            label: controller.downloading.value ? 'Downloading...' : 'Download PDF',
            icon: Icons.file_download_outlined,
            onTap: controller.downloading.value ? null : controller.downloadPdf,
          ),
        ),
      ),
      body: [
        const Center(child: HaloIcon(icon: Icons.check_rounded, tone: Tone.green)),
        const SizedBox(height: 16),
        Text(record.settled ? 'Payment successful' : 'Cash payment noted', textAlign: TextAlign.center, style: AppTextStyles.h2.copyWith(fontSize: 22)),
        const SizedBox(height: 6),
        Text(
          '${Fmt.rs(record.amount)} paid on ${record.date}',
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 16),
        DetailRows(rows: controller.rows, emphasizeLast: true),
      ],
    );
  }
}
