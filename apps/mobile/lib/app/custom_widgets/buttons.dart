import '../config/material.dart';

import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

enum ButtonKind { primary, danger, success }

/// Gradient call-to-action button (56 high, radius 16) from Figma.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.loading = false,
    this.kind = ButtonKind.primary,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool loading;
  final ButtonKind kind;

  LinearGradient get _gradient {
    switch (kind) {
      case ButtonKind.danger:
        return AppColors.dangerGradient;
      case ButtonKind.success:
        return AppColors.successGradient;
      case ButtonKind.primary:
        return AppColors.actionGradient;
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !loading;
    final shadow = _gradient.colors.first;
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: _gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: shadow.withValues(alpha: 0.28), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: enabled ? onTap : null,
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 10)],
                        Flexible(child: Text(label, style: AppTextStyles.button, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// White outlined button that sits under the primary one.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onTap, this.icon, this.height = 56});

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    // Faded when there is no action, same as the primary button.
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: SizedBox(
        height: height,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.white,
            foregroundColor: AppColors.navy,
            side: const BorderSide(color: AppColors.border, width: 1.2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 20, color: AppColors.navy), const SizedBox(width: 10)],
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis, style: AppTextStyles.button.copyWith(color: AppColors.navy)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Primary + secondary pair used at the bottom of most screens.
class ButtonPair extends StatelessWidget {
  const ButtonPair({super.key, required this.primary, this.secondary});

  final Widget primary;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        primary,
        if (secondary != null) ...[const SizedBox(height: 12), secondary!],
      ],
    );
  }
}

/// Flat solid button used inside dialogs and bottom sheets (48 high, radius 12).
class SolidButton extends StatelessWidget {
  const SolidButton({super.key, required this.label, required this.onTap, this.color = AppColors.blue});

  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: AppTextStyles.bodyStrong.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        child: Text(label),
      ),
    );
  }
}

class OutlineSmallButton extends StatelessWidget {
  const OutlineSmallButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: AppTextStyles.body.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        child: Text(label),
      ),
    );
  }
}

/// Blue text link, e.g. "View all 16" or "Resend in 00:28".
class LinkText extends StatelessWidget {
  const LinkText(this.text, {super.key, this.onTap, this.color = AppColors.blue, this.size = 14});

  final String text;
  final VoidCallback? onTap;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child:
            Text(text, style: AppTextStyles.small.copyWith(color: color, fontWeight: FontWeight.w600, fontSize: size)),
      ),
    );
  }
}
