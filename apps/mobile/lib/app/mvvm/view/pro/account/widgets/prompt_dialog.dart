import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../../custom_widgets/widgets.dart';

/// Dialog with a single text field. Used for OTP codes, the new phone
/// number and replies to reviews. Returns the entered text, or null.
class PromptDialog extends StatefulWidget {
  const PromptDialog({
    super.key,
    required this.title,
    required this.message,
    required this.label,
    required this.confirmText,
    required this.validator,
    this.hint,
    this.digits = 0,
    this.maxLines = 1,
  });

  final String title;
  final String message;
  final String label;
  final String confirmText;
  final String? Function(String) validator;
  final String? hint;

  /// When above zero the field only takes this many digits.
  final int digits;
  final int maxLines;

  static Future<String?> show({
    required String title,
    required String message,
    required String label,
    required String confirmText,
    required String? Function(String) validator,
    String? hint,
    int digits = 0,
    int maxLines = 1,
  }) {
    return Get.dialog<String>(
      PromptDialog(
        title: title,
        message: message,
        label: label,
        confirmText: confirmText,
        validator: validator,
        hint: hint,
        digits: digits,
        maxLines: maxLines,
      ),
      barrierColor: const Color(0xB3606F84),
    );
  }

  /// The 4 digit code step used before saving payout or phone changes.
  static Future<bool> otp(String sentTo) async {
    final code = await show(
      title: 'Enter the code',
      message: 'We sent a 4 digit code to $sentTo.',
      label: 'OTP code',
      hint: '0000',
      confirmText: 'Verify',
      digits: 4,
      validator: (v) => RegExp(r'^\d{4}$').hasMatch(v) ? null : 'Enter the 4 digit code',
    );
    return code != null;
  }

  @override
  State<PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<PromptDialog> {
  final _input = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _input.text.trim();
    final error = widget.validator(text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Get.back(result: text);
  }

  @override
  Widget build(BuildContext context) {
    final numeric = widget.digits > 0;
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, textAlign: TextAlign.center, style: AppTextStyles.h3.copyWith(fontSize: 19)),
            const SizedBox(height: 8),
            Text(widget.message, textAlign: TextAlign.center, style: AppTextStyles.body),
            const SizedBox(height: 18),
            LabeledField(
              label: widget.label,
              controller: _input,
              hint: widget.hint,
              error: _error,
              maxLines: widget.maxLines,
              keyboardType: numeric ? TextInputType.number : TextInputType.text,
              inputFormatters: numeric
                  ? [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(widget.digits)]
                  : null,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            const SizedBox(height: 20),
            SolidButton(label: widget.confirmText, onTap: _submit),
            const SizedBox(height: 12),
            OutlineSmallButton(label: 'Cancel', onTap: () => Get.back()),
          ],
        ),
      ),
    );
  }
}
