import 'package:get/get.dart';

import '../../../../config/app_images.dart';
import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../repository/session_repository.dart';

class OnboardingSlide {
  const OnboardingSlide(this.image, this.title, this.body);

  final String image;
  final String title;
  final String body;
}

/// C-02 Language & Onboarding Carousel.
class OnboardingController extends GetxController {
  OnboardingController({SessionRepository? session}) : _session = session ?? Get.find<SessionRepository>();

  final SessionRepository _session;

  final pageController = PageController();
  final page = 0.obs;

  final slides = const [
    OnboardingSlide(
      AppImages.onboarding,
      'Describe the problem.\nWe find the right pro.',
      'Tell us what is wrong by text, voice or photo. Needora identifies the issue and matches you with verified professionals nearby.',
    ),
    OnboardingSlide(
      AppImages.electrician,
      'AI finds the\nright expert.',
      'Our AI reads your report, checks for safety risks and suggests the trade you need, so the right professional arrives prepared.',
    ),
    OnboardingSlide(
      AppImages.bathroom,
      'Verified fix,\nrecorded.',
      'Approve the quote before work starts, pay safely and keep a record of every visit in your job history.',
    ),
  ];

  RxString get language => _session.language;

  bool get isLast => page.value == slides.length - 1;

  void setLanguage(String value) => _session.language.value = value;

  void next() {
    if (isLast) {
      finish();
      return;
    }
    pageController.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOut);
  }

  Future<void> finish() async {
    await _session.markOnboarded();
    Get.offAllNamed(AppRoutes.cPhone);
  }

  /// Onboarding is the first screen after the mode sheet, so back goes to the
  /// splash which asks "How will you use Needora?" again.
  void backToStart() => Get.offAllNamed(AppRoutes.splash);

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
