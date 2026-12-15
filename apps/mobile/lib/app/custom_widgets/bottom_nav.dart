import '../config/material.dart';

import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

class NavItem {
  const NavItem(this.label, this.icon, this.activeIcon);

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// White bottom bar with line icons; the active tab is blue with a soft pill.
class NBottomNav extends StatelessWidget {
  const NBottomNav({super.key, required this.items, required this.index, required this.onTap, this.badges = const {}});

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;
  final Map<int, bool> badges;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDF1F6))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(child: _item(items[i], i == index, badges[i] ?? false, () => onTap(i))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(NavItem item, bool active, bool badge, VoidCallback tap) {
    final color = active ? AppColors.blue : AppColors.muted;
    return InkWell(
      onTap: tap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: active ? AppColors.blueTint : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(active ? item.activeIcon : item.icon, color: color, size: 24),
              ),
              if (badge)
                Positioned(
                  right: 12,
                  top: 2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(item.label,
              style: AppTextStyles.caption.copyWith(color: color, fontWeight: active ? FontWeight.w600 : FontWeight.w400)),
        ],
      ),
    );
  }
}
