import 'package:get/get.dart';

import '../../../custom_widgets/widgets.dart';
import '../../view_model/shell/pro_shell_controller.dart';
import '../pro/dashboard/dashboard_view.dart';
import '../pro/earnings/earnings_view.dart';
import '../pro/jobs/pro_jobs_view.dart';
import '../pro/profile/pro_profile_view.dart';
import '../pro/requests/requests_view.dart';

class ProShellView extends GetView<ProShellController> {
  const ProShellView({super.key});

  static const _items = [
    NavItem('Home', Icons.home_outlined, Icons.home_rounded),
    NavItem('Requests', Icons.notifications_none_rounded, Icons.notifications_rounded),
    NavItem('Jobs', Icons.build_outlined, Icons.build_rounded),
    NavItem('Earnings', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded),
    NavItem('Profile', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    // keep our own reference: on sign out this screen rebuilds once while it
    // animates away, after GetX has already removed the controller
    final shell = controller;
    return Obx(
      () => PopScope(
        canPop: shell.index.value == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) shell.openTab(0);
        },
        child: Scaffold(
          body: IndexedStack(
            index: shell.index.value,
            children: const [
              ProDashboardView(),
              JobRequestsView(),
              ProJobsView(),
              EarningsView(),
              ProProfileView(),
            ],
          ),
          bottomNavigationBar: NBottomNav(items: _items, index: shell.index.value, onTap: shell.openTab),
        ),
      ),
    );
  }
}
