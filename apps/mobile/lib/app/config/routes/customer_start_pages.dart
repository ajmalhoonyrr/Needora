import 'package:get/get.dart';

import '../../mvvm/view/customer/catalogue/catalogue_view.dart';
import '../../mvvm/view/customer/catalogue/inspection_view.dart';
import '../../mvvm/view/customer/catalogue/project_scope_view.dart';
import '../../mvvm/view/customer/catalogue/service_detail_view.dart';
import '../../mvvm/view/customer/catalogue/waitlist_view.dart';
import '../../mvvm/view/customer/onboarding/consent_view.dart';
import '../../mvvm/view/customer/onboarding/location_view.dart';
import '../../mvvm/view/customer/onboarding/onboarding_view.dart';
import '../../mvvm/view/customer/onboarding/otp_view.dart';
import '../../mvvm/view/customer/onboarding/phone_view.dart';
import '../../mvvm/view/customer/onboarding/profile_setup_view.dart';
import '../../mvvm/view/customer/request/ai_processing_view.dart';
import '../../mvvm/view/customer/request/assessment_view.dart';
import '../../mvvm/view/customer/request/brief_view.dart';
import '../../mvvm/view/customer/request/camera_view.dart';
import '../../mvvm/view/customer/request/composer_view.dart';
import '../../mvvm/view/customer/request/questions_view.dart';
import '../../mvvm/view/customer/request/safety_alert_view.dart';
import '../../mvvm/view_model/customer/catalogue/catalogue_controller.dart';
import '../../mvvm/view_model/customer/catalogue/inspection_controller.dart';
import '../../mvvm/view_model/customer/catalogue/project_scope_controller.dart';
import '../../mvvm/view_model/customer/catalogue/service_detail_controller.dart';
import '../../mvvm/view_model/customer/catalogue/waitlist_controller.dart';
import '../../mvvm/view_model/customer/onboarding/consent_controller.dart';
import '../../mvvm/view_model/customer/onboarding/location_controller.dart';
import '../../mvvm/view_model/customer/onboarding/onboarding_controller.dart';
import '../../mvvm/view_model/customer/onboarding/otp_controller.dart';
import '../../mvvm/view_model/customer/onboarding/phone_controller.dart';
import '../../mvvm/view_model/customer/onboarding/profile_setup_controller.dart';
import '../../mvvm/view_model/customer/request/ai_processing_controller.dart';
import '../../mvvm/view_model/customer/request/assessment_controller.dart';
import '../../mvvm/view_model/customer/request/brief_controller.dart';
import '../../mvvm/view_model/customer/request/camera_controller.dart';
import '../../mvvm/view_model/customer/request/composer_controller.dart';
import '../../mvvm/view_model/customer/request/questions_controller.dart';
import '../../mvvm/view_model/customer/request/safety_alert_controller.dart';
import '../app_routes.dart';

final List<GetPage> customerStartPages = [
  // Onboarding and sign in
  GetPage(
    name: AppRoutes.cOnboarding,
    page: () => const OnboardingView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => OnboardingController())),
  ),
  GetPage(
    name: AppRoutes.cPhone,
    page: () => const PhoneView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => PhoneController())),
  ),
  GetPage(
    name: AppRoutes.cOtp,
    page: () => const OtpView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => OtpController())),
  ),
  GetPage(
    name: AppRoutes.cProfileSetup,
    page: () => const ProfileSetupView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ProfileSetupController())),
  ),
  GetPage(
    name: AppRoutes.cLocation,
    page: () => const LocationView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => LocationController())),
  ),
  GetPage(
    name: AppRoutes.cConsent,
    page: () => const ConsentView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ConsentController())),
  ),

  // AI request
  GetPage(
    name: AppRoutes.cComposer,
    page: () => const ComposerView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ComposerController())),
  ),
  GetPage(
    name: AppRoutes.cCamera,
    page: () => const CameraView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => CameraController())),
  ),
  GetPage(
    name: AppRoutes.cAiProcessing,
    page: () => const AiProcessingView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => AiProcessingController())),
  ),
  GetPage(
    name: AppRoutes.cQuestions,
    page: () => const QuestionsView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => QuestionsController())),
  ),
  GetPage(
    name: AppRoutes.cAssessment,
    page: () => const AssessmentView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => AssessmentController())),
  ),
  GetPage(
    name: AppRoutes.cSafetyAlert,
    page: () => const SafetyAlertView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => SafetyAlertController())),
  ),
  GetPage(
    name: AppRoutes.cBrief,
    page: () => const BriefView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => BriefController())),
  ),

  // Browse and direct booking
  GetPage(
    name: AppRoutes.cCatalogue,
    page: () => const CatalogueView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => CatalogueController())),
  ),
  GetPage(
    name: AppRoutes.cServiceDetail,
    page: () => const ServiceDetailView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ServiceDetailController())),
  ),
  GetPage(
    name: AppRoutes.cProjectScope,
    page: () => const ProjectScopeView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => ProjectScopeController())),
  ),
  GetPage(
    name: AppRoutes.cInspection,
    page: () => const InspectionView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => InspectionController())),
  ),
  GetPage(
    name: AppRoutes.cWaitlist,
    page: () => const WaitlistView(),
    binding: BindingsBuilder(() => Get.lazyPut(() => WaitlistController())),
  ),
];
