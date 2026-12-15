import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../repository/pro_repository.dart';
import '../../../model/models.dart';
import 'pro_settings_menu.dart';

/// P-23 Chat, Notifications, Settings & Support.
class MessagesController extends GetxController {
  MessagesController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  static const tabs = ['Chats', 'Alerts', 'Support'];

  final tab = 0.obs;

  RxList<ChatThread> get threads => _repo.threads;
  RxList<AppNotice> get notices => _repo.notices;

  void openThread(ChatThread t) {
    if (t.support) {
      Get.toNamed(AppRoutes.pHelp);
      return;
    }
    Get.toNamed(AppRoutes.chat, arguments: {'side': 'pro', 'jobId': t.jobId, 'name': t.name, 'subtitle': t.last});
  }

  void openInbox() => Get.toNamed(AppRoutes.pInbox);

  void openHelp() => Get.toNamed(AppRoutes.pHelp);

  void newTicket() => Get.toNamed(AppRoutes.cNewTicket);

  void openSettings() => ProSettingsMenu.open();
}
