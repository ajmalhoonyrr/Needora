import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/pro/earnings/transaction_controller.dart';
import '../account/widgets/pro_tiles.dart';

/// P-35 Earnings Transaction & Statement Detail.
class TransactionView extends GetView<TransactionController> {
  const TransactionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.current.value == null) {
        return const NPage(title: 'Transaction', subtitle: 'Loading...', body: [Center(child: CircularProgressIndicator())]);
      }
      return _page();
    });
  }

  Widget _page() {
    final txn = controller.txn;
    return NPage(
      title: 'Transaction',
      subtitle: 'Earning detail',
      bottom: ButtonPair(
        primary: PrimaryButton(label: 'Open job', onTap: controller.openJob),
        secondary: Obx(
          () => SecondaryButton(
            label: controller.downloading.value ? 'Preparing statement...' : 'Download statement',
            onTap: controller.downloading.value ? null : controller.downloadStatement,
          ),
        ),
      ),
      body: [
        DetailRows(rows: controller.rows, emphasizeLast: true),
        const SizedBox(height: 14),
        RowTile(
          title: 'Payment method',
          subtitle: controller.isCash ? 'Cash on site' : 'Paid online',
          icon: Icons.account_balance_wallet_outlined,
          tone: Tone.green,
          trailing: TrailText(txn.method, color: AppColors.green),
        ),
        RowTile(
          title: 'Status',
          subtitle: txn.status,
          icon: Icons.check_rounded,
          trailing: TrailText(txn.status == 'Settled' ? 'Done' : 'Pending'),
        ),
      ],
    );
  }
}
