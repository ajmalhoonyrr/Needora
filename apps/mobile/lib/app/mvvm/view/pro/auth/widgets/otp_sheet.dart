import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../../custom_widgets/widgets.dart';

/// Bottom sheet with four code boxes. Pops with the typed code.
/// One hidden text field takes the input (same as the customer OTP screen),
/// so fast typing or pasting the code never loses a digit.
class OtpSheet extends StatefulWidget {
  const OtpSheet({super.key, required this.phone});

  final String phone;

  @override
  State<OtpSheet> createState() => _OtpSheetState();
}

class _OtpSheetState extends State<OtpSheet> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  String? _error;

  String get _code => _input.text;

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() => _error = null);
    // all four digits typed, no need to press Verify
    if (value.length == 4) _verify();
  }

  void _verify() {
    if (_code.length < 4) {
      setState(() => _error = 'Enter the 4 digit code');
      return;
    }
    Get.back(result: _code);
  }

  @override
  Widget build(BuildContext context) {
    // the sheet route already sits above the keyboard, so only keep clear of the phone's bottom bar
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
            Text('Enter verification code', style: AppTextStyles.h3.copyWith(fontSize: 19)),
            const SizedBox(height: 8),
            Text('We sent a 4 digit code to ${widget.phone}', style: AppTextStyles.small.copyWith(fontSize: 14)),
            const SizedBox(height: 20),
            _codeBoxes(),
            if (_error != null) FieldError(_error!),
            const SizedBox(height: 20),
            SolidButton(label: 'Verify', onTap: _verify),
            const SizedBox(height: 12),
            OutlineSmallButton(label: 'Cancel', onTap: () => Get.back()),
          ],
        ),
      ),
    );
  }

  Widget _codeBoxes() {
    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Stack(
        children: [
          Opacity(
            opacity: 0,
            child: SizedBox(
              height: 64,
              child: TextField(
                controller: _input,
                focusNode: _focus,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                showCursor: false,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: _onChanged,
                decoration: const InputDecoration(counterText: '', border: InputBorder.none),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: _box(i))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _box(int i) {
    final filled = i < _code.length;
    final current = i == _code.length;
    return Container(
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? AppColors.blueTint.withValues(alpha: 0.6) : AppColors.field,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: filled || current ? AppColors.blue : AppColors.border,
          width: filled || current ? 1.6 : 1.2,
        ),
      ),
      child: filled ? Text(_code[i], style: AppTextStyles.h2.copyWith(color: AppColors.blue)) : null,
    );
  }
}
