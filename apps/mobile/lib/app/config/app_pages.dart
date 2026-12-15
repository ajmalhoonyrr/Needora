import 'package:get/get.dart';

import '../mvvm/view/common/chat/chat_view.dart';
import '../mvvm/view/common/splash/splash_view.dart';
import '../mvvm/view/shell/customer_shell_view.dart';
import '../mvvm/view/shell/pro_shell_view.dart';
import '../mvvm/view_model/common/chat/chat_controller.dart';
import '../mvvm/view_model/common/splash/splash_controller.dart';
import '../mvvm/view_model/shell/customer_shell_controller.dart';
import '../mvvm/view_model/shell/pro_shell_controller.dart';
import 'app_routes.dart';
import 'routes/customer_jobs_pages.dart';
import 'routes/customer_start_pages.dart';
import 'routes/pro_account_pages.dart';
import 'routes/pro_work_pages.dart';

class AppPages {
  AppPages._();

  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => SplashController())),
    ),
    GetPage(
      name: AppRoutes.cShell,
      page: () => const CustomerShellView(),
      binding: CustomerShellBinding(),
    ),
    GetPage(
      name: AppRoutes.pShell,
      page: () => const ProShellView(),
      binding: ProShellBinding(),
    ),
    GetPage(
      name: AppRoutes.chat,
      page: () => const ChatView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => ChatController())),
    ),
    ...customerStartPages,
    ...customerJobsPages,
    ...proWorkPages,
    ...proAccountPages,
  ];
}
