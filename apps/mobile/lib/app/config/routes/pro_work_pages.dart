import 'package:get/get.dart';

import '../../mvvm/view/pro/active_job/active_job_view.dart';
import '../../mvvm/view/pro/active_job/arrival_view.dart';
import '../../mvvm/view/pro/active_job/cancel_job_view.dart';
import '../../mvvm/view/pro/active_job/change_order_view.dart';
import '../../mvvm/view/pro/active_job/completion_view.dart';
import '../../mvvm/view/pro/active_job/quote_builder_view.dart';
import '../../mvvm/view/pro/active_job/quote_history_view.dart';
import '../../mvvm/view/pro/active_job/safety_report_view.dart';
import '../../mvvm/view/pro/active_job/site_issue_view.dart';
import '../../mvvm/view/pro/active_job/visit_detail_view.dart';
import '../../mvvm/view/pro/active_job/work_progress_view.dart';
import '../../mvvm/view/pro/apply/area_view.dart';
import '../../mvvm/view/pro/apply/documents_view.dart';
import '../../mvvm/view/pro/apply/payout_view.dart';
import '../../mvvm/view/pro/apply/personal_view.dart';
import '../../mvvm/view/pro/apply/pricing_view.dart';
import '../../mvvm/view/pro/apply/skills_view.dart';
import '../../mvvm/view/pro/apply/status_view.dart';
import '../../mvvm/view/pro/auth/welcome_view.dart';
import '../../mvvm/view/pro/jobs/dispute_view.dart';
import '../../mvvm/view/pro/requests/decline_view.dart';
import '../../mvvm/view/pro/requests/request_detail_view.dart';
import '../../mvvm/view/pro/requests/request_expired_view.dart';
import '../../mvvm/view_model/pro/active_job/active_job_controller.dart';
import '../../mvvm/view_model/pro/active_job/arrival_controller.dart';
import '../../mvvm/view_model/pro/active_job/cancel_job_controller.dart';
import '../../mvvm/view_model/pro/active_job/change_order_controller.dart';
import '../../mvvm/view_model/pro/active_job/completion_controller.dart';
import '../../mvvm/view_model/pro/active_job/quote_builder_controller.dart';
import '../../mvvm/view_model/pro/active_job/quote_history_controller.dart';
import '../../mvvm/view_model/pro/active_job/safety_report_controller.dart';
import '../../mvvm/view_model/pro/active_job/site_issue_controller.dart';
import '../../mvvm/view_model/pro/active_job/visit_detail_controller.dart';
import '../../mvvm/view_model/pro/active_job/work_progress_controller.dart';
import '../../mvvm/view_model/pro/apply/area_controller.dart';
import '../../mvvm/view_model/pro/apply/documents_controller.dart';
import '../../mvvm/view_model/pro/apply/payout_controller.dart';
import '../../mvvm/view_model/pro/apply/personal_controller.dart';
import '../../mvvm/view_model/pro/apply/pricing_controller.dart';
import '../../mvvm/view_model/pro/apply/skills_controller.dart';
import '../../mvvm/view_model/pro/apply/status_controller.dart';
import '../../mvvm/view_model/pro/auth/welcome_controller.dart';
import '../../mvvm/view_model/pro/jobs/dispute_controller.dart';
import '../../mvvm/view_model/pro/requests/decline_controller.dart';
import '../../mvvm/view_model/pro/requests/request_detail_controller.dart';
import '../../mvvm/view_model/pro/requests/request_expired_controller.dart';
import '../app_routes.dart';

final List<GetPage> proWorkPages = [
  // Sign in and application (P-01 to P-08)
  GetPage(
    name: AppRoutes.pWelcome,
    page: () => const ProWelcomeView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ProWelcomeController())),
  ),
  GetPage(
    name: AppRoutes.pPersonal,
    page: () => const PersonalDetailsView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => PersonalDetailsController())),
  ),
  GetPage(
    name: AppRoutes.pSkills,
    page: () => const SkillsView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => SkillsController())),
  ),
  GetPage(
    name: AppRoutes.pDocuments,
    page: () => const DocumentsView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => DocumentsController())),
  ),
  GetPage(
    name: AppRoutes.pArea,
    page: () => const ServiceAreaView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ServiceAreaController())),
  ),
  GetPage(
    name: AppRoutes.pPricing,
    page: () => const PricingView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => PricingController())),
  ),
  GetPage(
    name: AppRoutes.pPayout,
    page: () => const PayoutSetupView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => PayoutSetupController())),
  ),
  GetPage(
    name: AppRoutes.pStatus,
    page: () => const ApplicationStatusView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ApplicationStatusController())),
  ),

  // Requests (P-11, P-24, P-25)
  GetPage(
    name: AppRoutes.pRequestDetail,
    page: () => const RequestDetailView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => RequestDetailController())),
  ),
  GetPage(
    name: AppRoutes.pExpired,
    page: () => const RequestExpiredView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => RequestExpiredController())),
  ),
  GetPage(
    name: AppRoutes.pDecline,
    page: () => const DeclineView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => DeclineController())),
  ),

  // Active job (P-12 to P-16, P-26 to P-31)
  GetPage(
    name: AppRoutes.pActiveJob,
    page: () => const ActiveJobView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ActiveJobController())),
  ),
  GetPage(
    name: AppRoutes.pArrival,
    page: () => const ArrivalView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ArrivalController())),
  ),
  GetPage(
    name: AppRoutes.pVisitDetail,
    page: () => const VisitDetailView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => VisitDetailController())),
  ),
  GetPage(
    name: AppRoutes.pQuoteBuilder,
    page: () => const QuoteBuilderView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => QuoteBuilderController())),
  ),
  GetPage(
    name: AppRoutes.pQuoteHistory,
    page: () => const QuoteHistoryView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => QuoteHistoryController())),
  ),
  GetPage(
    name: AppRoutes.pWorkProgress,
    page: () => const WorkProgressView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => WorkProgressController())),
  ),
  GetPage(
    name: AppRoutes.pChangeOrder,
    page: () => const ChangeOrderView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ChangeOrderController())),
  ),
  GetPage(
    name: AppRoutes.pCompletion,
    page: () => const CompletionView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => CompletionController())),
  ),
  GetPage(
    name: AppRoutes.pCancelJob,
    page: () => const CancelJobView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => CancelJobController())),
  ),
  GetPage(
    name: AppRoutes.pSiteIssue,
    page: () => const SiteIssueView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => SiteIssueController())),
  ),
  GetPage(
    name: AppRoutes.pSafety,
    page: () => const SafetyReportView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => SafetyReportController())),
  ),
  GetPage(
    name: AppRoutes.pDispute,
    page: () => const DisputeView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => DisputeController())),
  ),
];
