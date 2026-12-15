import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../model/models.dart';
import '../../../view_model/customer/payment/payments_controller.dart';
import 'widgets/method_style.dart';

/// C-43 Payments.
class PaymentsView extends GetView<PaymentsController> {
  const PaymentsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final payments = controller.payments;
      return NPage(
        title: 'Payments',
        subtitle: 'Receipts for all your jobs',
        body: [
          AmountPanel(
            label: 'Paid this month',
            amount: Fmt.rs(controller.total),
            caption: '${payments.length} payment${payments.length == 1 ? '' : 's'}',
          ),
          const SizedBox(height: 16),
          if (payments.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No payments yet',
              message: 'Receipts appear here after you pay for a job.',
            ),
          for (final p in payments) ...[
            _row(p),
            const SizedBox(height: 12),
          ],
        ],
      );
    });
  }

  Widget _row(PaymentRecord p) {
    final (icon, tone) = methodStyle(p.method);
    return ListRowCard(
      title: p.title,
      subtitle: '${p.date.split(' ').take(2).join(' ')} · ${p.method}',
      icon: icon,
      tone: tone,
      trailing: Text(Fmt.rs(p.amount), style: AppTextStyles.bodyStrong),
      onTap: () => controller.open(p),
    );
  }
}
