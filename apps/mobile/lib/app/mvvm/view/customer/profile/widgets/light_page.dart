import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../../custom_widgets/widgets.dart';

/// Light page like the tab roots (NTabPage) but pushed on top of the shell,
/// so it has its own Scaffold and a small back button above the title.
class LightPage extends StatelessWidget {
  const LightPage({super.key, required this.title, this.subtitle, required this.children});

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment(0, 0.2),
              colors: [Color(0xFFDCEAFE), AppColors.canvas],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    tooltip: 'Back',
                    onPressed: () => Get.back(),
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
                    icon: const Icon(Icons.chevron_left_rounded, color: AppColors.navy),
                  ),
                ),
                const SizedBox(height: 8),
                Text(title, style: AppTextStyles.display.copyWith(fontSize: 28)),
                if (subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(subtitle!, style: AppTextStyles.small.copyWith(fontSize: 14)),
                ],
                const SizedBox(height: 16),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
