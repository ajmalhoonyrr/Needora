import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/common/splash/splash_controller.dart';

/// C-01 Splash & Session Check.
class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF021630), Color(0xFF07306B), Color(0xFF0A4FC7)],
            ),
          ),
          child: Stack(
            children: [
              // Faint rings behind the logo
              for (final size in [520.0, 380.0, 250.0])
                Center(
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.06), width: 1.5),
                    ),
                  ),
                ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Image.asset(AppImages.appIcon, width: 120, height: 120),
                    ),
                    const SizedBox(height: 26),
                    Text('Needora',
                        style: AppTextStyles.display.copyWith(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(
                      'YOUR PROBLEM. OUR AI. REAL SOLUTIONS.',
                      style: AppTextStyles.caption.copyWith(color: Colors.white.withValues(alpha: 0.8), letterSpacing: 2.4),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 70,
                child: Column(
                  children: [
                    SizedBox(
                      width: 140,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Obx(
                          () => LinearProgressIndicator(
                            value: controller.progress.value,
                            minHeight: 4,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            valueColor: const AlwaysStoppedAnimation(AppColors.sparkGreen),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Checking your session...',
                        style: AppTextStyles.small.copyWith(color: Colors.white.withValues(alpha: 0.75))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
