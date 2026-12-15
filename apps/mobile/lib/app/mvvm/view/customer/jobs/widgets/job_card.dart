import '../../../../../custom_widgets/widgets.dart';

/// Job row used on My jobs and Visit history: category tile, title, one or
/// two lines under it and an optional trailing widget.
class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.line,
    this.caption,
    this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final Tone tone;
  final String title;
  final String line;
  final String? caption;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            IconTile(icon: icon, tone: tone, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyStrong),
                  const SizedBox(height: 2),
                  Text(line, style: AppTextStyles.small),
                  if (caption != null) ...[
                    const SizedBox(height: 2),
                    Text(caption!, style: AppTextStyles.caption),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
  }
}

/// Small blue dot shown when a job needs the customer's attention.
class ActionDot extends StatelessWidget {
  const ActionDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle),
    );
  }
}
