import 'package:get/get.dart';

import '../../../custom_widgets/widgets.dart';
import '../../../repository/customer_repository.dart';
import '../../view_model/shell/customer_shell_controller.dart';
import '../customer/catalogue/catalogue_view.dart';
import '../customer/home/home_view.dart';
import '../customer/jobs/my_jobs_view.dart';
import '../customer/notifications/notifications_view.dart';
import '../customer/profile/profile_view.dart';

class CustomerShellView extends GetView<CustomerShellController> {
  const CustomerShellView({super.key});

  static const _items = [
    NavItem('Home', Icons.home_outlined, Icons.home_rounded),
    NavItem('Browse', Icons.search_rounded, Icons.search_rounded),
    NavItem('Jobs', Icons.work_outline_rounded, Icons.work_rounded),
    NavItem('Alerts', Icons.notifications_none_rounded, Icons.notifications_rounded),
    NavItem('Profile', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    // keep our own reference: on sign out this screen rebuilds once while it
    // animates away, after GetX has already removed the controller
    final shell = controller;
    final repo = Get.find<CustomerRepository>();
    return Obx(
      () => PopScope(
        // Back on another tab returns to Home before leaving the app.
        canPop: shell.index.value == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) shell.openTab(0);
        },
        child: Scaffold(
          backgroundColor: AppColors.canvas,
          body: IndexedStack(
            index: shell.index.value,
            children: const [
              CustomerHomeView(),
              CatalogueView(asTab: true),
              MyJobsView(),
              NotificationsView(),
              CustomerProfileView(),
            ],
          ),
          bottomNavigationBar: NBottomNav(
            items: _items,
            index: shell.index.value,
            onTap: shell.openTab,
            badges: {3: repo.unreadCount > 0},
          ),
        ),
      ),
    );
  }
}
