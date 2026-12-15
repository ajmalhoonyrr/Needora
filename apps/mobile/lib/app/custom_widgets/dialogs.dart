import 'package:get/get.dart';

import '../config/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import 'buttons.dart';
import 'choices.dart';

/// Key used by [AppToast]; set on GetMaterialApp.scaffoldMessengerKey.
final messengerKey = GlobalKey<ScaffoldMessengerState>();

enum DialogKind { info, warning, danger, success, question }

/// Centered white dialogs from the "Modals, overlays and UI states" page.
class AppDialogs {
  AppDialogs._();

  /// Returns true when the primary button is pressed.
  static Future<bool> confirm({
    required String title,
    required String message,
    required String confirmText,
    String cancelText = 'Cancel',
    DialogKind kind = DialogKind.question,
    IconData? icon,
  }) async {
    final result = await Get.dialog<bool>(
      _NDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        kind: kind,
        icon: icon,
      ),
      barrierColor: const Color(0xB3606F84),
    );
    return result ?? false;
  }

  /// Permission rationale (location, camera, notifications).
  /// Returns true for "Allow", false for the alternative.
  static Future<bool> permission({
    required String title,
    required String message,
    required String allowText,
    required String otherText,
  }) {
    return confirm(
      title: title,
      message: message,
      confirmText: allowText,
      cancelText: otherText,
      kind: DialogKind.info,
      icon: Icons.radio_button_checked_rounded,
    );
  }
}

class _NDialog extends StatelessWidget {
  const _NDialog({
    required this.title,
    required this.message,
    required this.confirmText,
    required this.cancelText,
    required this.kind,
    this.icon,
  });

  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final DialogKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg, IconData fallback) = switch (kind) {
      DialogKind.info => (AppColors.blue, AppColors.blueTint, Icons.radio_button_checked_rounded),
      DialogKind.warning => (AppColors.orange, AppColors.warningTint, Icons.priority_high_rounded),
      DialogKind.danger => (AppColors.error, AppColors.errorTint, Icons.priority_high_rounded),
      DialogKind.success => (AppColors.green, AppColors.greenTint, Icons.check_rounded),
      DialogKind.question => (AppColors.blue, AppColors.blueTint, Icons.question_mark_rounded),
    };
    final buttonColor = kind == DialogKind.danger || kind == DialogKind.warning ? AppColors.error : AppColors.blue;

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 36),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon ?? fallback, color: fg, size: 26),
              ),
            ),
            const SizedBox(height: 14),
            Text(title, textAlign: TextAlign.center, style: AppTextStyles.h3.copyWith(fontSize: 19)),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center, style: AppTextStyles.body),
            const SizedBox(height: 20),
            SolidButton(label: confirmText, color: buttonColor, onTap: () => Get.back(result: true)),
            const SizedBox(height: 12),
            OutlineSmallButton(label: cancelText, onTap: () => Get.back(result: false)),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheets with radio options (filters, time slots, language, reasons).
class AppSheets {
  AppSheets._();

  /// Shows a list of options and returns the chosen index, or null if dismissed.
  static Future<int?> choose({
    required String title,
    String? subtitle,
    required List<String> options,
    int? initial,
    String actionText = 'Confirm',
    String? secondaryText,
    int? secondaryResult,
    bool dismissible = true,
  }) {
    return Get.bottomSheet<int>(
      _ChooseSheet(
        title: title,
        subtitle: subtitle,
        options: options,
        initial: initial,
        actionText: actionText,
        secondaryText: secondaryText,
        secondaryResult: secondaryResult,
      ),
      isScrollControlled: true,
      isDismissible: dismissible,
      enableDrag: dismissible,
      barrierColor: const Color(0xB3606F84),
    );
  }
}

class _ChooseSheet extends StatefulWidget {
  const _ChooseSheet({
    required this.title,
    this.subtitle,
    required this.options,
    this.initial,
    required this.actionText,
    this.secondaryText,
    this.secondaryResult,
  });

  final String title;
  final String? subtitle;
  final List<String> options;
  final int? initial;
  final String actionText;
  final String? secondaryText;
  final int? secondaryResult;

  @override
  State<_ChooseSheet> createState() => _ChooseSheetState();
}

class _ChooseSheetState extends State<_ChooseSheet> {
  late int? _picked = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 12, 24, 16 + MediaQuery.of(context).padding.bottom),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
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
          Text(widget.title, style: AppTextStyles.h3.copyWith(fontSize: 19)),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 8),
            Text(widget.subtitle!, style: AppTextStyles.small.copyWith(fontSize: 14)),
          ],
          const SizedBox(height: 16),
          // Long lists scroll so the buttons stay visible on small phones.
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (var i = 0; i < widget.options.length; i++)
                    SheetOption(
                      label: widget.options[i],
                      selected: _picked == i,
                      onTap: () => setState(() => _picked = i),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          SolidButton(
            label: widget.actionText,
            onTap: _picked == null ? null : () => Get.back(result: _picked),
          ),
          if (widget.secondaryText != null) ...[
            const SizedBox(height: 12),
            OutlineSmallButton(label: widget.secondaryText!, onTap: () => Get.back(result: widget.secondaryResult)),
          ],
        ],
      ),
    );
  }
}

/// Short confirmation message at the bottom of the screen.
class AppToast {
  AppToast._();

  static void show(String message, {bool error = false}) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          // Sits above the bottom buttons so it never blocks the next tap.
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 150),
          backgroundColor: error ? AppColors.error : AppColors.navy,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          duration: const Duration(seconds: 2),
          content: Row(
            children: [
              Icon(error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                  color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(message, style: AppTextStyles.small.copyWith(color: Colors.white, fontSize: 14))),
            ],
          ),
        ),
      );
  }
}
