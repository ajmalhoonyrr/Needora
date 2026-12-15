import '../config/material.dart';

import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

const cardShadow = [BoxShadow(color: Color(0x14011C3C), blurRadius: 24, offset: Offset(0, 8))];

/// White rounded card with the soft Figma shadow.
class NCard extends StatelessWidget {
  const NCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color = AppColors.white,
    this.borderColor,
    this.radius = 20,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color color;
  final Color? borderColor;
  final double radius;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? const Color(0xFFEEF2F7), width: borderColor != null ? 1.5 : 1),
        boxShadow: shadow ? cardShadow : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Rounded square with a white icon on a coloured gradient (customer side)
/// or a coloured icon on a soft tint (pro side, [soft] = true).
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, this.tone = Tone.blue, this.size = 48, this.soft = false});

  final IconData icon;
  final Tone tone;
  final double size;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: soft ? null : tone.gradient,
        color: soft ? tone.tint : null,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: soft ? null : [BoxShadow(color: tone.color.withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Icon(icon, color: soft ? tone.color : Colors.white, size: size * 0.48),
    );
  }
}

/// Card row: icon tile, title, subtitle and a trailing widget (chevron by default).
class ListRowCard extends StatelessWidget {
  const ListRowCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.tone = Tone.blue,
    this.softIcon = false,
    this.leading,
    this.trailing,
    this.onTap,
    this.extra,
    this.showChevron = true,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Tone tone;
  final bool softIcon;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? extra;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return NCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          if (leading != null) leading! else if (icon != null) IconTile(icon: icon!, tone: tone, soft: softIcon, size: 46),
          if (leading != null || icon != null) const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyStrong),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppTextStyles.small),
                ],
                if (extra != null) ...[
                  const SizedBox(height: 2),
                  Text(extra!, style: AppTextStyles.caption),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (trailing != null)
            trailing!
          else if (showChevron && onTap != null)
            const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
        ],
      ),
    );
  }
}

/// Label/value rows separated by dividers (Category / Plumbing ...).
/// The last row is drawn bold with a blue value when [emphasizeLast] is set.
class DetailRows extends StatelessWidget {
  const DetailRows({super.key, required this.rows, this.emphasizeLast = false, this.compact = false});

  final List<(String, String)> rows;
  final bool emphasizeLast;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return NCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: Color(0xFFEDF1F6)),
            _row(rows[i], emphasizeLast && i == rows.length - 1),
          ],
        ],
      ),
    );
  }

  Widget _row((String, String) row, bool strong) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 12 : 18),
      child: Row(
        children: [
          Text(row.$1,
              style: strong ? AppTextStyles.bodyStrong : AppTextStyles.body.copyWith(color: AppColors.slate)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              row.$2,
              textAlign: TextAlign.right,
              style: AppTextStyles.bodyStrong.copyWith(
                color: strong ? AppColors.blue : AppColors.navy,
                fontSize: strong ? 16 : 15,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Soft panel with a big amount: "TOTAL QUOTE / Rs 4,500 / Valid for 24 hours".
class AmountPanel extends StatelessWidget {
  const AmountPanel({super.key, required this.label, required this.amount, this.caption, this.captionColor});

  final String label;
  final String amount;
  final String? caption;
  final Color? captionColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(gradient: AppColors.amountGradient, borderRadius: BorderRadius.circular(22)),
      child: Column(
        children: [
          Text(label.toUpperCase(), style: AppTextStyles.label),
          const SizedBox(height: 8),
          Text(amount, style: AppTextStyles.amount),
          if (caption != null) ...[
            const SizedBox(height: 8),
            Text(caption!,
                style: AppTextStyles.small.copyWith(color: captionColor ?? AppColors.success, fontWeight: FontWeight.w500)),
          ],
        ],
      ),
    );
  }
}

/// Navy-to-blue card used on the Pro side (earnings, trust score, status).
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.kicker, required this.value, this.caption, this.badge, this.child, this.valueSize = 34});

  final String kicker;
  final String value;
  final String? caption;
  final String? badge;
  final Widget? child;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: AppColors.blue.withValues(alpha: 0.25), blurRadius: 22, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(kicker.toUpperCase(),
                    style: AppTextStyles.label.copyWith(color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
              ),
              if (badge != null) LiveBadge(badge!),
            ],
          ),
          const SizedBox(height: 8),
          Text(value,
              style: AppTextStyles.amount.copyWith(color: Colors.white, fontSize: valueSize, fontWeight: FontWeight.w800)),
          if (caption != null) ...[
            const SizedBox(height: 6),
            Text(caption!, style: AppTextStyles.small.copyWith(color: Colors.white.withValues(alpha: 0.82), fontSize: 14)),
          ],
          if (child != null) child!,
        ],
      ),
    );
  }
}

/// "● IN PROGRESS" style badge on hero cards.
class LiveBadge extends StatelessWidget {
  const LiveBadge(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppColors.sparkGreen, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(text.toUpperCase(),
              style: AppTextStyles.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 0.6)),
        ],
      ),
    );
  }
}

/// Small status pill: "Completed", "Cancelled", "Default", "Top rated".
class StatusPill extends StatelessWidget {
  const StatusPill(this.text, {super.key, this.tone = Tone.green});

  final String text;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: tone.tint, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: AppTextStyles.caption.copyWith(color: tone.onTint, fontWeight: FontWeight.w600)),
    );
  }
}

/// Tinted note with an icon (blue info, green success, amber warning, red alert).
class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.text, this.tone = Tone.blue, this.icon, this.onTap});

  final String text;
  final Tone tone;
  final IconData? icon;
  final VoidCallback? onTap;

  IconData get _defaultIcon {
    switch (tone) {
      case Tone.green:
        return Icons.verified_user_outlined;
      case Tone.orange:
        return Icons.auto_awesome_outlined;
      case Tone.red:
        return Icons.warning_amber_rounded;
      default:
        return Icons.auto_awesome_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tone.tint,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon ?? _defaultIcon, color: tone.onTint, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text,
                    style: AppTextStyles.small.copyWith(color: tone.onTint, fontWeight: FontWeight.w500, fontSize: 13.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.onAction, this.top = 20});

  final String text;
  final String? action;
  final VoidCallback? onAction;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(text, style: AppTextStyles.h3)),
          if (action != null)
            InkWell(
              onTap: onAction,
              child: Text(action!, style: AppTextStyles.small.copyWith(color: AppColors.blue, fontWeight: FontWeight.w600, fontSize: 14)),
            ),
        ],
      ),
    );
  }
}

/// Small stat box (pro dashboard KPIs, trust metrics).
class StatBox extends StatelessWidget {
  const StatBox({super.key, required this.label, required this.value, this.caption, this.tone = Tone.blue, this.icon, this.onTap});

  final String label;
  final String value;
  final String? caption;
  final Tone tone;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tone.tint.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null) ...[Icon(icon, size: 15, color: tone.color), const SizedBox(width: 4)],
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.slate)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(value, style: AppTextStyles.h2.copyWith(color: tone.onTint, fontSize: 22)),
              if (caption != null) ...[
                const SizedBox(height: 4),
                Text(caption!, style: AppTextStyles.caption.copyWith(color: AppColors.slate)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Big round status icon with halo, used on success / waiting / alert screens.
class HaloIcon extends StatelessWidget {
  const HaloIcon({super.key, required this.icon, this.tone = Tone.blue, this.size = 84});

  final IconData icon;
  final Tone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size + 40,
      height: size + 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: tone.tint),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: tone.gradient,
          boxShadow: [BoxShadow(color: tone.color.withValues(alpha: 0.35), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.42),
      ),
    );
  }
}

/// Centered empty state used by lists with nothing to show.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 12),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(color: AppColors.blueTint, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.blue, size: 32),
          ),
          const SizedBox(height: 16),
          Text(title, style: AppTextStyles.h3, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(message, style: AppTextStyles.small, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
