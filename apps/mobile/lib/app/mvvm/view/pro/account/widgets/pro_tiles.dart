import '../../../../../custom_widgets/widgets.dart';

/// A toggle inside its own white card, as on the Pro settings screens.
class ToggleTile extends StatelessWidget {
  const ToggleTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// Optional tap on the text part (e.g. pick working hours).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        child: ToggleRow(
          title: title,
          subtitle: subtitle,
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.green,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

/// Coloured word at the end of a row: "Change", "Reply", "2 min".
class TrailText extends StatelessWidget {
  const TrailText(this.text, {super.key, this.color = AppColors.blue});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTextStyles.bodyStrong.copyWith(color: color, fontSize: 14.5));
  }
}

/// ListRowCard with the usual 12px gap under it.
class RowTile extends StatelessWidget {
  const RowTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.tone = Tone.blue,
    this.trailing,
    this.extra,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Tone tone;
  final Widget? trailing;
  final String? extra;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListRowCard(
        title: title,
        subtitle: subtitle,
        icon: icon,
        tone: tone,
        softIcon: true,
        trailing: trailing,
        extra: extra,
        onTap: onTap,
      ),
    );
  }
}
