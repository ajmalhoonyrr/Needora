import 'package:get/get.dart';

import '../../mvvm/view/pro/account/help_view.dart';
import '../../mvvm/view/pro/account/inbox_view.dart';
import '../../mvvm/view/pro/account/messages_view.dart';
import '../../mvvm/view/pro/account/notification_settings_view.dart';
import '../../mvvm/view/pro/account/reverify_view.dart';
import '../../mvvm/view/pro/account/security_view.dart';
import '../../mvvm/view/pro/earnings/payout_method_view.dart';
import '../../mvvm/view/pro/earnings/payout_request_view.dart';
import '../../mvvm/view/pro/earnings/transaction_view.dart';
import '../../mvvm/view/pro/profile/availability_view.dart';
import '../../mvvm/view/pro/profile/coverage_view.dart';
import '../../mvvm/view/pro/profile/reviews_view.dart';
import '../../mvvm/view/pro/profile/trust_score_view.dart';
import '../../mvvm/view_model/pro/account/help_controller.dart';
import '../../mvvm/view_model/pro/account/inbox_controller.dart';
import '../../mvvm/view_model/pro/account/messages_controller.dart';
import '../../mvvm/view_model/pro/account/notification_settings_controller.dart';
import '../../mvvm/view_model/pro/account/reverify_controller.dart';
import '../../mvvm/view_model/pro/account/security_controller.dart';
import '../../mvvm/view_model/pro/earnings/payout_method_controller.dart';
import '../../mvvm/view_model/pro/earnings/payout_request_controller.dart';
import '../../mvvm/view_model/pro/earnings/transaction_controller.dart';
import '../../mvvm/view_model/pro/profile/availability_controller.dart';
import '../../mvvm/view_model/pro/profile/coverage_controller.dart';
import '../../mvvm/view_model/pro/profile/reviews_controller.dart';
import '../../mvvm/view_model/pro/profile/trust_score_controller.dart';
import '../app_routes.dart';

final List<GetPage> proAccountPages = [
  GetPage(
    name: AppRoutes.pTrust,
    page: () => const TrustScoreView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TrustScoreController())),
  ),
  GetPage(
    name: AppRoutes.pAvailability,
    page: () => const AvailabilityView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => AvailabilityController())),
  ),
  GetPage(
    name: AppRoutes.pReviews,
    page: () => const ReviewsView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ReviewsController())),
  ),
  GetPage(
    name: AppRoutes.pMessages,
    page: () => const MessagesView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => MessagesController())),
  ),
  GetPage(
    name: AppRoutes.pPayoutMethod,
    page: () => const PayoutMethodView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => PayoutMethodController())),
  ),
  GetPage(
    name: AppRoutes.pPayoutRequest,
    page: () => const PayoutRequestView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => PayoutRequestController())),
  ),
  GetPage(
    name: AppRoutes.pTransaction,
    page: () => const TransactionView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TransactionController())),
  ),
  GetPage(
    name: AppRoutes.pInbox,
    page: () => const InboxView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => InboxController())),
  ),
  GetPage(
    name: AppRoutes.pNotificationPrefs,
    page: () => const NotificationSettingsView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => NotificationSettingsController())),
  ),
  GetPage(
    name: AppRoutes.pSecurity,
    page: () => const SecurityView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => SecurityController())),
  ),
  GetPage(
    name: AppRoutes.pHelp,
    page: () => const HelpView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => HelpController())),
  ),
  GetPage(
    name: AppRoutes.pReverify,
    page: () => const ReverifyView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ReverifyController())),
  ),
  GetPage(
    name: AppRoutes.pCoverage,
    page: () => const CoverageView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => CoverageController())),
  ),
];
