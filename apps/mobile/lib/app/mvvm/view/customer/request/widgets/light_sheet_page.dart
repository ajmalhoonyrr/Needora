import 'package:flutter/services.dart';

import '../../../../../custom_widgets/widgets.dart';

/// Soft blue page with one big white card, used by the composer (C-09)
/// and the AI processing screen (C-11).
class LightSheetPage extends StatelessWidget {
  const LightSheetPage({
    super.key,
    required this.title,
    required this.subtitle,
    this.onBack,
    this.bottom,
    required this.children,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBack;
  final Widget? bottom;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFD7ECF8), Color(0xFFF1F6FC)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
                        children: [
                          if (onBack != null) ...[
                            Align(alignment: Alignment.centerLeft, child: _backButton()),
                            const SizedBox(height: 18),
                          ],
                          Text(title, style: AppTextStyles.h2.copyWith(fontSize: 24)),
                          const SizedBox(height: 10),
                          Text(subtitle, style: AppTextStyles.small.copyWith(fontSize: 14)),
                          const SizedBox(height: 20),
                          ...children,
                        ],
                      ),
                    ),
                    if (bottom != null) Padding(padding: const EdgeInsets.fromLTRB(22, 4, 22, 22), child: bottom),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _backButton() {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onBack,
        child: const SizedBox(width: 44, height: 44, child: Icon(Icons.chevron_left_rounded, color: AppColors.navy)),
      ),
    );
  }
}
