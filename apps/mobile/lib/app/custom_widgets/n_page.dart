import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../config/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

enum HeaderTone { navy, red }

/// The standard Needora screen from Figma: dark gradient header with a back
/// button, big title and subtitle, then a white sheet with rounded top
/// corners. Primary actions go in [bottom].
class NPage extends StatelessWidget {
  const NPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.bottom,
    this.trailing,
    this.leading,
    this.showBack = true,
    this.onBack,
    this.tone = HeaderTone.navy,
    this.scrollable = true,
    this.bodyPadding = const EdgeInsets.fromLTRB(20, 20, 20, 16),
    this.bottomNav,
  });

  final String title;
  final String? subtitle;
  final List<Widget> body;
  final Widget? bottom;
  final Widget? trailing;
  final Widget? leading;
  final bool showBack;
  final VoidCallback? onBack;
  final HeaderTone tone;
  final bool scrollable;
  final EdgeInsets bodyPadding;
  final Widget? bottomNav;

  @override
  Widget build(BuildContext context) {
    // with the keyboard open there is little height left, so the header gets smaller
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final content = scrollable
        ? ListView(padding: bodyPadding, children: body)
        : Padding(padding: bodyPadding, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: body));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.white,
        bottomNavigationBar: bottomNav,
        body: Stack(
          children: [
            Positioned.fill(child: HeaderBackground(tone: tone)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, typing ? 24 : 38),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (leading != null)
                              leading!
                            else if (showBack)
                              HeaderCircleButton(
                                icon: Icons.chevron_left_rounded,
                                tooltip: 'Back',
                                onTap: onBack ?? () => Get.back(),
                              )
                            else
                              const SizedBox(height: 40),
                            const Spacer(),
                            if (trailing != null) trailing!,
                          ],
                        ),
                        SizedBox(height: typing ? 8 : 18),
                        Text(
                          title,
                          maxLines: typing ? 1 : null,
                          overflow: typing ? TextOverflow.ellipsis : null,
                          style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: typing ? 22 : null),
                        ),
                        if (subtitle != null && !typing) ...[
                          const SizedBox(height: 6),
                          Text(
                            subtitle!,
                            style: AppTextStyles.small.copyWith(color: Colors.white.withValues(alpha: 0.78), fontSize: 14),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final actions = bottom == null
                            ? null
                            : SafeArea(
                                top: false,
                                minimum: EdgeInsets.only(bottom: bottomNav == null ? 16 : 8),
                                child: Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 0), child: bottom),
                              );
                        // very short space (small phone, big font, keyboard open):
                        // scroll the buttons with the content instead of overflowing
                        if (scrollable && actions != null && box.maxHeight < 150) {
                          return ListView(
                            padding: EdgeInsets.zero,
                            children: [Padding(padding: bodyPadding, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: body)), actions],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [Expanded(child: content), if (actions != null) actions],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dark navy gradient with the soft teal glow seen on every Figma header.
/// The red tone is used for safety, dispute and cancel screens.
class HeaderBackground extends StatelessWidget {
  const HeaderBackground({super.key, this.tone = HeaderTone.navy});

  final HeaderTone tone;

  @override
  Widget build(BuildContext context) {
    final red = tone == HeaderTone.red;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: red
                  ? const [Color(0xFF2B0710), Color(0xFF5E141C)]
                  : const [Color(0xFF021630), Color(0xFF06284D)],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.95, -0.55),
              radius: 1.1,
              colors: red
                  ? [const Color(0xFFB0454B).withValues(alpha: 0.75), Colors.transparent]
                  : [const Color(0xFF13686C).withValues(alpha: 0.8), Colors.transparent],
            ),
          ),
        ),
      ],
    );
  }
}

class HeaderCircleButton extends StatelessWidget {
  const HeaderCircleButton({super.key, required this.icon, required this.onTap, this.tooltip});

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: Colors.white.withValues(alpha: 0.14),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 40, height: 40, child: Icon(icon, color: Colors.white, size: 24)),
        ),
      ),
    );
  }
}

/// Small translucent pill on the header, e.g. "Step 3 of 4" or "Match 1 of 3".
class HeaderPill extends StatelessWidget {
  const HeaderPill(this.text, {super.key, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(text, style: AppTextStyles.small.copyWith(color: Colors.white, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }
}

/// Light page used for the customer tab roots (My jobs, Notifications,
/// Saved professionals, My profile): soft blue top, title on the canvas.
class NTabPage extends StatelessWidget {
  const NTabPage({super.key, required this.title, this.subtitle, required this.children, this.header});

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: DecoratedBox(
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
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: [
              Text(title, style: AppTextStyles.display.copyWith(fontSize: 28)),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(subtitle!, style: AppTextStyles.small.copyWith(fontSize: 14)),
              ],
              if (header != null) ...[const SizedBox(height: 16), header!],
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
