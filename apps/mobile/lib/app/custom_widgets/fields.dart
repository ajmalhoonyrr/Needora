import 'package:flutter/services.dart';

import '../config/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

/// Customer style field: label inside the box above the value, leading icon,
/// blue border while focused and green border with a tick when valid.
class NField extends StatefulWidget {
  const NField({
    super.key,
    required this.label,
    this.controller,
    this.icon,
    this.hint,
    this.valid = false,
    this.error,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.readOnly = false,
    this.onTap,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController? controller;
  final IconData? icon;
  final String? hint;
  final bool valid;
  final String? error;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextCapitalization textCapitalization;

  @override
  State<NField> createState() => _NFieldState();
}

class _NFieldState extends State<NField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null;
    final borderColor = hasError
        ? AppColors.error
        : widget.valid
            ? AppColors.green
            : _focus.hasFocus
                ? AppColors.blue
                : AppColors.border;
    final thick = hasError || widget.valid || _focus.hasFocus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: widget.readOnly ? widget.onTap : () => _focus.requestFocus(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: thick ? 1.6 : 1.1),
            ),
            child: Row(
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 22, color: AppColors.slate),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.label.toUpperCase(), style: AppTextStyles.label.copyWith(fontSize: 10.5)),
                      TextField(
                        controller: widget.controller,
                        focusNode: _focus,
                        readOnly: widget.readOnly,
                        onTap: widget.onTap,
                        keyboardType: widget.keyboardType,
                        inputFormatters: widget.inputFormatters,
                        textCapitalization: widget.textCapitalization,
                        onChanged: widget.onChanged,
                        style: AppTextStyles.bodyStrong.copyWith(fontSize: 16),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.only(top: 3),
                          hintText: widget.hint,
                          hintStyle: AppTextStyles.body.copyWith(color: AppColors.muted),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.valid) const Icon(Icons.check_rounded, color: AppColors.green, size: 22),
              ],
            ),
          ),
        ),
        if (hasError) FieldError(widget.error!),
      ],
    );
  }
}

/// Pro style field: uppercase label above a grey filled box.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    this.controller,
    this.icon,
    this.hint,
    this.valid = false,
    this.error,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.readOnly = false,
    this.onTap,
    this.maxLines = 1,
    this.suffixText,
  });

  final String label;
  final TextEditingController? controller;
  final IconData? icon;
  final String? hint;
  final bool valid;
  final String? error;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;
  final int maxLines;
  final String? suffixText;

  @override
  Widget build(BuildContext context) {
    final multi = maxLines > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTextStyles.label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          maxLines: maxLines,
          minLines: multi ? maxLines : 1,
          keyboardType: multi ? TextInputType.multiline : keyboardType,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          style: AppTextStyles.bodyStrong.copyWith(fontWeight: multi ? FontWeight.w400 : FontWeight.w500, fontSize: 16),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.field,
            hintText: hint,
            hintStyle: AppTextStyles.body.copyWith(color: AppColors.muted),
            errorText: error,
            prefixIcon: icon == null ? null : Icon(icon, color: AppColors.slate, size: 21),
            suffixIcon: valid ? const Icon(Icons.check_rounded, color: AppColors.green) : null,
            suffixText: suffixText,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: multi ? 14 : 18),
            enabledBorder: _border(AppColors.border),
            focusedBorder: _border(AppColors.blue, 1.6),
            errorBorder: _border(AppColors.error),
            focusedErrorBorder: _border(AppColors.error, 1.6),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color c, [double w = 1.2]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
}

/// Multi-line note box with the label inside, e.g. "ANYTHING ELSE? (OPTIONAL)".
class NoteBox extends StatelessWidget {
  const NoteBox({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.lines = 3,
    this.error,
    this.onChanged,
    this.maxLength,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final int lines;
  final String? error;
  final ValueChanged<String>? onChanged;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          decoration: BoxDecoration(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: error != null ? AppColors.error : AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: AppTextStyles.label.copyWith(fontSize: 10.5)),
              TextField(
                controller: controller,
                minLines: lines,
                maxLines: lines + 2,
                maxLength: maxLength,
                onChanged: onChanged,
                style: AppTextStyles.body.copyWith(color: AppColors.navy),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  counterText: '',
                  contentPadding: const EdgeInsets.only(top: 6),
                  hintText: hint,
                  hintStyle: AppTextStyles.body.copyWith(color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
        if (error != null) FieldError(error!),
      ],
    );
  }
}

class FieldError extends StatelessWidget {
  const FieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(message, style: AppTextStyles.caption.copyWith(color: AppColors.error)),
    );
  }
}

/// Rounded search bar with an optional blue filter button.
class SearchBox extends StatelessWidget {
  const SearchBox({super.key, required this.hint, this.controller, this.onChanged, this.onFilter, this.readOnly = false, this.onTap});

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilter;
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.only(left: 16, right: 8),
      decoration: BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: AppColors.slate, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              readOnly: readOnly,
              onTap: onTap,
              style: AppTextStyles.body.copyWith(color: AppColors.navy),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: hint,
                hintStyle: AppTextStyles.body.copyWith(color: AppColors.muted),
              ),
            ),
          ),
          if (onFilter != null)
            Material(
              color: AppColors.blue,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onFilter,
                child: const SizedBox(
                    width: 42, height: 42, child: Icon(Icons.filter_alt_outlined, color: Colors.white, size: 22)),
              ),
            ),
        ],
      ),
    );
  }
}
