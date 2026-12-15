import '../../../../../custom_widgets/widgets.dart';

class MenuItem {
  const MenuItem(this.label, this.icon, this.tone, this.onTap);

  final String label;
  final IconData icon;
  final Tone tone;
  final VoidCallback onTap;
}

/// One white card with icon rows split by dividers (My profile menu,
/// help topics).
class MenuCard extends StatelessWidget {
  const MenuCard({super.key, required this.items});

  final List<MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return NCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 18, endIndent: 18, color: Color(0xFFEDF1F6)),
            _row(items[i]),
          ],
        ],
      ),
    );
  }

  Widget _row(MenuItem item) {
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: [
            IconTile(icon: item.icon, tone: item.tone, size: 44),
            const SizedBox(width: 14),
            Expanded(child: Text(item.label, style: AppTextStyles.body.copyWith(color: AppColors.navy, fontSize: 16))),
            const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
          ],
        ),
      ),
    );
  }
}
