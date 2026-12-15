import 'package:get/get.dart';

import '../../mvvm/view/customer/addresses/address_edit_view.dart';
import '../../mvvm/view/customer/addresses/addresses_view.dart';
import '../../mvvm/view/customer/completion/completion_view.dart';
import '../../mvvm/view/customer/completion/dispute_view.dart';
import '../../mvvm/view/customer/completion/rating_view.dart';
import '../../mvvm/view/customer/jobs/job_record_view.dart';
import '../../mvvm/view/customer/jobs/visit_history_view.dart';
import '../../mvvm/view/customer/matching/matches_view.dart';
import '../../mvvm/view/customer/matching/pro_profile_view.dart';
import '../../mvvm/view/customer/matching/request_sent_view.dart';
import '../../mvvm/view/customer/payment/gateway_view.dart';
import '../../mvvm/view/customer/payment/payment_view.dart';
import '../../mvvm/view/customer/payment/payments_view.dart';
import '../../mvvm/view/customer/payment/receipt_view.dart';
import '../../mvvm/view/customer/profile/edit_profile_view.dart';
import '../../mvvm/view/customer/profile/leave_view.dart';
import '../../mvvm/view/customer/profile/notification_prefs_view.dart';
import '../../mvvm/view/customer/profile/privacy_view.dart';
import '../../mvvm/view/customer/profile/saved_pros_view.dart';
import '../../mvvm/view/customer/quote/quote_review_view.dart';
import '../../mvvm/view/customer/quote_changes/quote_changes_view.dart';
import '../../mvvm/view/customer/support/help_centre_view.dart';
import '../../mvvm/view/customer/support/help_view.dart';
import '../../mvvm/view/customer/support/legal_view.dart';
import '../../mvvm/view/customer/support/new_ticket_view.dart';
import '../../mvvm/view/customer/support/ticket_view.dart';
import '../../mvvm/view/customer/tracking/attachment_view.dart';
import '../../mvvm/view/customer/tracking/cancel_request_view.dart';
import '../../mvvm/view/customer/tracking/emergency_view.dart';
import '../../mvvm/view/customer/tracking/reschedule_view.dart';
import '../../mvvm/view/customer/tracking/tracking_view.dart';
import '../../mvvm/view_model/customer/addresses/address_edit_controller.dart';
import '../../mvvm/view_model/customer/addresses/addresses_controller.dart';
import '../../mvvm/view_model/customer/completion/completion_controller.dart';
import '../../mvvm/view_model/customer/completion/dispute_controller.dart';
import '../../mvvm/view_model/customer/completion/rating_controller.dart';
import '../../mvvm/view_model/customer/jobs/job_record_controller.dart';
import '../../mvvm/view_model/customer/jobs/visit_history_controller.dart';
import '../../mvvm/view_model/customer/matching/matches_controller.dart';
import '../../mvvm/view_model/customer/matching/pro_profile_controller.dart';
import '../../mvvm/view_model/customer/matching/request_sent_controller.dart';
import '../../mvvm/view_model/customer/payment/gateway_controller.dart';
import '../../mvvm/view_model/customer/payment/payment_controller.dart';
import '../../mvvm/view_model/customer/payment/payments_controller.dart';
import '../../mvvm/view_model/customer/payment/receipt_controller.dart';
import '../../mvvm/view_model/customer/profile/edit_profile_controller.dart';
import '../../mvvm/view_model/customer/profile/leave_controller.dart';
import '../../mvvm/view_model/customer/profile/notification_prefs_controller.dart';
import '../../mvvm/view_model/customer/profile/privacy_controller.dart';
import '../../mvvm/view_model/customer/profile/saved_pros_controller.dart';
import '../../mvvm/view_model/customer/quote/quote_review_controller.dart';
import '../../mvvm/view_model/customer/quote_changes/quote_changes_controller.dart';
import '../../mvvm/view_model/customer/support/help_centre_controller.dart';
import '../../mvvm/view_model/customer/support/help_controller.dart';
import '../../mvvm/view_model/customer/support/legal_controller.dart';
import '../../mvvm/view_model/customer/support/new_ticket_controller.dart';
import '../../mvvm/view_model/customer/support/ticket_controller.dart';
import '../../mvvm/view_model/customer/tracking/attachment_controller.dart';
import '../../mvvm/view_model/customer/tracking/cancel_request_controller.dart';
import '../../mvvm/view_model/customer/tracking/emergency_controller.dart';
import '../../mvvm/view_model/customer/tracking/reschedule_controller.dart';
import '../../mvvm/view_model/customer/tracking/tracking_controller.dart';
import '../app_routes.dart';

final List<GetPage> customerJobsPages = [
  GetPage(
    name: AppRoutes.cQuote,
    page: () => const QuoteReviewView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => QuoteReviewController())),
  ),

  // Matching and tracking
  GetPage(
    name: AppRoutes.cMatches,
    page: () => const MatchesView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => MatchesController())),
  ),
  GetPage(
    name: AppRoutes.cProProfile,
    page: () => const ProProfileView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ProProfileController())),
  ),
  GetPage(
    name: AppRoutes.cRequestSent,
    page: () => const RequestSentView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => RequestSentController())),
  ),
  GetPage(
    name: AppRoutes.cTracking,
    page: () => const TrackingView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TrackingController())),
  ),
  GetPage(
    name: AppRoutes.cAttachment,
    page: () => const AttachmentView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => AttachmentController())),
  ),
  GetPage(
    name: AppRoutes.cReschedule,
    page: () => const RescheduleView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => RescheduleController())),
  ),
  GetPage(
    name: AppRoutes.cCancel,
    page: () => const CancelRequestView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => CancelRequestController())),
  ),
  GetPage(
    name: AppRoutes.cEmergency,
    page: () => const EmergencyView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => EmergencyController())),
  ),
  GetPage(
    name: AppRoutes.cQuoteChanges,
    page: () => const QuoteChangesView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => QuoteChangesController())),
  ),

  // Completion and payment
  GetPage(
    name: AppRoutes.cCompletion,
    page: () => const CompletionView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => CompletionController())),
  ),
  GetPage(
    name: AppRoutes.cPayment,
    page: () => const PaymentView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => PaymentController())),
  ),
  GetPage(
    name: AppRoutes.cGateway,
    page: () => const GatewayView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => GatewayController())),
  ),
  GetPage(
    name: AppRoutes.cReceipt,
    page: () => const ReceiptView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ReceiptController())),
  ),
  GetPage(
    name: AppRoutes.cPayments,
    page: () => const PaymentsView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => PaymentsController())),
  ),
  GetPage(
    name: AppRoutes.cRating,
    page: () => const RatingView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => RatingController())),
  ),
  GetPage(
    name: AppRoutes.cDispute,
    page: () => const DisputeView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => DisputeController())),
  ),
  GetPage(
    name: AppRoutes.cJobRecord,
    page: () => const JobRecordView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => JobRecordController())),
  ),
  GetPage(
    name: AppRoutes.cVisitHistory,
    page: () => const VisitHistoryView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => VisitHistoryController())),
  ),

  // Account
  GetPage(
    name: AppRoutes.cSavedPros,
    page: () => const SavedProsView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => SavedProsController())),
  ),
  GetPage(
    name: AppRoutes.cAddresses,
    page: () => const AddressesView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => AddressesController())),
  ),
  GetPage(
    name: AppRoutes.cAddressEdit,
    page: () => const AddressEditView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => AddressEditController())),
  ),
  GetPage(
    name: AppRoutes.cNotificationPrefs,
    page: () => const NotificationPrefsView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => NotificationPrefsController())),
  ),
  GetPage(
    name: AppRoutes.cEditProfile,
    page: () => const EditProfileView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => EditProfileController())),
  ),
  GetPage(
    name: AppRoutes.cPrivacy,
    page: () => const PrivacyView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => PrivacyController())),
  ),
  GetPage(
    name: AppRoutes.cLeave,
    page: () => const LeaveView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => LeaveController())),
  ),

  // Support and legal
  GetPage(
    name: AppRoutes.cHelp,
    page: () => const HelpView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => HelpController())),
  ),
  GetPage(
    name: AppRoutes.cHelpCentre,
    page: () => const HelpCentreView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => HelpCentreController())),
  ),
  GetPage(
    name: AppRoutes.cNewTicket,
    page: () => const NewTicketView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => NewTicketController())),
  ),
  GetPage(
    name: AppRoutes.cTicket,
    page: () => const TicketView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => TicketController())),
  ),
  GetPage(
    name: AppRoutes.cLegal,
    page: () => const LegalView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => LegalController())),
  ),
];
