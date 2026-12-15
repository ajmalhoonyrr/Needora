import 'package:get/get.dart';

import '../../../../../custom_widgets/widgets.dart';

class SettingsItem {
  const SettingsItem(this.label, this.icon, {this.tone = Tone.blue});

  final String label;
  final IconData icon;
  final Tone tone;
}

/// Settings list as a bottom sheet. One tap opens the item, so the
/// user does not have to pick and then press a second button.
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key, required this.items});

  final List<SettingsItem> items;

  static Future<int?> show(List<SettingsItem> items) {
    return Get.bottomSheet<int>(
      SettingsSheet(items: items),
      isScrollControlled: true,
      barrierColor: const Color(0xB3606F84),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Container(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.85),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 12, 24, 12 + media.padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 46,
              height: 5,
              margin: const EdgeInsets.only(bottom: 18, top: 6),
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)),
            ),
          ),
          Text('Settings', style: AppTextStyles.h3.copyWith(fontSize: 19)),
          const SizedBox(height: 8),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.border),
              itemBuilder: (_, i) => _row(items[i], i),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(SettingsItem item, int i) {
    final danger = item.tone == Tone.red;
    return InkWell(
      onTap: () => Get.back(result: i),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            IconTile(icon: item.icon, tone: item.tone, size: 40, soft: true),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.label,
                style: AppTextStyles.bodyStrong.copyWith(color: danger ? AppColors.error : AppColors.navy),
              ),
            ),
            if (!danger) const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
