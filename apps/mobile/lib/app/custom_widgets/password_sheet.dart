import 'package:get/get.dart';

import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import '../config/material.dart';
import 'buttons.dart';
import 'fields.dart';
import 'dialogs.dart';
import '../services/api_client.dart';

/// Bottom sheet that asks for the account password. Pops with what was typed,
/// the screen that opened it does the sign in. Used by the customer phone
/// screen (C-03) and the pro welcome screen (P-01).
class PasswordSheet extends StatefulWidget {
  const PasswordSheet({super.key, required this.phone});

  final String phone;

  /// Opens the sheet, returns null when it is closed without a password.
  static Future<String?> open(String phone) {
    return Get.bottomSheet<String>(
      PasswordSheet(phone: phone),
      isScrollControlled: true,
      barrierColor: const Color(0xB3606F84),
    );
  }

  @override
  State<PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<PasswordSheet> {
  final _input = TextEditingController();
  bool _hidden = true;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _submit() {
    if (_input.text.isEmpty) {
      setState(() => _error = 'Enter your password');
      return;
    }
    Get.back(result: _input.text);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Sign in with password', style: AppTextStyles.h3.copyWith(fontSize: 19)),
            const SizedBox(height: 8),
            Text('Password for ${widget.phone}', style: AppTextStyles.small.copyWith(fontSize: 14)),
            const SizedBox(height: 20),
            TextField(
              controller: _input,
              autofocus: true,
              obscureText: _hidden,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _submit(),
              style: AppTextStyles.bodyStrong.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.field,
                hintText: 'Password',
                hintStyle: AppTextStyles.body.copyWith(color: AppColors.muted),
                prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.slate, size: 21),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _hidden = !_hidden),
                  icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      color: AppColors.slate, size: 21),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                enabledBorder: _border(_error == null ? AppColors.border : AppColors.error),
                focusedBorder: _border(_error == null ? AppColors.blue : AppColors.error, 1.6),
              ),
            ),
            if (_error != null) FieldError(_error!),
            const SizedBox(height: 20),
            SolidButton(label: 'Sign in', onTap: _submit),
            const SizedBox(height: 12),
            OutlineSmallButton(label: 'Cancel', onTap: () => Get.back()),
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color c, [double w = 1.2]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
}

/// Sheet to set or change the password from the security / privacy screen.
/// Pops with (current, new); current is null when the account has no password yet.
class SetPasswordSheet extends StatefulWidget {
  const SetPasswordSheet({super.key, required this.hasPassword});

  final bool hasPassword;

  static Future<(String?, String)?> open({required bool hasPassword}) {
    return Get.bottomSheet<(String?, String)>(
      SetPasswordSheet(hasPassword: hasPassword),
      isScrollControlled: true,
      barrierColor: const Color(0xB3606F84),
    );
  }

  @override
  State<SetPasswordSheet> createState() => _SetPasswordSheetState();
}

class _SetPasswordSheetState extends State<SetPasswordSheet> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _again = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _again.dispose();
    super.dispose();
  }

  void _save() {
    String? error;
    if (widget.hasPassword && _current.text.isEmpty) {
      error = 'Enter your current password';
    } else if (_next.text.length < 8) {
      error = 'Use at least 8 characters';
    } else if (_next.text != _again.text) {
      error = 'The two passwords do not match';
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Get.back(result: (widget.hasPassword ? _current.text : null, _next.text));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.hasPassword ? 'Change password' : 'Set a password', style: AppTextStyles.h3.copyWith(fontSize: 19)),
            const SizedBox(height: 8),
            Text('You can still sign in with a code by SMS.', style: AppTextStyles.small.copyWith(fontSize: 14)),
            const SizedBox(height: 18),
            if (widget.hasPassword) ...[
              _field(_current, 'Current password'),
              const SizedBox(height: 12),
            ],
            _field(_next, 'New password (8+ characters)'),
            const SizedBox(height: 12),
            _field(_again, 'Repeat new password'),
            if (_error != null) FieldError(_error!),
            const SizedBox(height: 20),
            SolidButton(label: 'Save password', onTap: _save),
            const SizedBox(height: 12),
            OutlineSmallButton(label: 'Cancel', onTap: () => Get.back()),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      obscureText: true,
      onChanged: (_) => setState(() => _error = null),
      style: AppTextStyles.bodyStrong.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.field,
        hintText: hint,
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.muted),
        prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.slate, size: 21),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border, width: 1.2)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.blue, width: 1.6)),
      ),
    );
  }
}

/// Opens [SetPasswordSheet] and saves the result; shared by both apps.
Future<void> changePassword(Future<void> Function(String password, String? current) save, bool hasPassword) async {
  final result = await SetPasswordSheet.open(hasPassword: hasPassword);
  if (result == null) return;
  try {
    await save(result.$2, result.$1);
    AppToast.show('Password saved');
  } catch (e) {
    AppToast.show(e is ApiException ? e.message : 'Could not save the password', error: true);
  }
}
