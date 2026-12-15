import '../../../../../custom_widgets/widgets.dart';

/// Photo with online dot, name, one line under it and the Verified /
/// Available now pills. Used on the pro profile (C-17) and job record (C-27).
class ProHeader extends StatelessWidget {
  const ProHeader({super.key, required this.name, required this.line, this.photo});

  final String name;
  final String line;
  final String? photo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Avatar(image: photo, name: name, size: 96, online: true),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppTextStyles.h2),
              const SizedBox(height: 4),
              Text(line, style: AppTextStyles.small.copyWith(fontSize: 14)),
              const SizedBox(height: 8),
              const Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusPill('Verified'),
                  StatusPill('Available now', tone: Tone.blue),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Row of small stars, filled up to [count].
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.count, this.size = 16});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Icon(i < count ? Icons.star_rounded : Icons.star_outline_rounded, size: size, color: AppColors.orange),
      ],
    );
  }
}
