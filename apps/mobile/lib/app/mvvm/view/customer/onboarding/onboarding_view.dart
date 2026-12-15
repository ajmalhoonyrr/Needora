import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/onboarding/onboarding_controller.dart';

/// C-02 Language & Onboarding Carousel.
class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: PopScope(
        canPop: Navigator.of(context).canPop(),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.backToStart();
        },
        child: _scaffold(context),
      ),
    );
  }

  Widget _scaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: controller.pageController,
              itemCount: controller.slides.length,
              onPageChanged: (i) => controller.page.value = i,
              itemBuilder: (context, i) => _slide(context, controller.slides[i]),
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: SecondaryButton(label: 'Skip', onTap: controller.finish),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Obx(
                      () => PrimaryButton(
                        label: controller.isLast ? 'Get started' : 'Next',
                        icon: Icons.arrow_forward_rounded,
                        onTap: controller.next,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slide(BuildContext context, OnboardingSlide slide) {
    final top = MediaQuery.of(context).padding.top;
    // leave room for the text and buttons, so small phones still show the whole slide
    final photo = (MediaQuery.of(context).size.height - 380).clamp(220.0, 470.0);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
              child: Image.asset(slide.image, height: photo + top, width: double.infinity, fit: BoxFit.cover),
            ),
            Positioned(top: top + 14, left: 16, child: _backButton(context)),
            Positioned(top: top + 14, right: 16, child: _languageToggle()),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 22, 28, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _dots(),
              const SizedBox(height: 20),
              Text(slide.title, style: AppTextStyles.h1.copyWith(fontSize: 27, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              Text(slide.body, style: AppTextStyles.body),
            ],
          ),
        ),
      ],
    );
  }

  Widget _backButton(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: canPop ? () => Get.back() : controller.backToStart,
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(Icons.chevron_left_rounded, color: AppColors.navy, size: 26),
        ),
      ),
    );
  }

  Widget _dots() {
    return Obx(
      () => Row(
        children: [
          for (var i = 0; i < controller.slides.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 6),
              width: controller.page.value == i ? 28 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: controller.page.value == i ? AppColors.blue : AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }

  Widget _languageToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Obx(
        () => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 6, right: 2),
              child: Icon(Icons.language_rounded, size: 18, color: AppColors.navy),
            ),
            _languageOption('English', 'English'),
            Container(width: 1, height: 16, color: AppColors.border),
            _languageOption('اردو', 'Urdu'),
          ],
        ),
      ),
    );
  }

  Widget _languageOption(String label, String value) {
    final selected = controller.language.value == value;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => controller.setLanguage(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Text(
          label,
          style: AppTextStyles.small.copyWith(
            color: selected ? AppColors.navy : AppColors.muted,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
