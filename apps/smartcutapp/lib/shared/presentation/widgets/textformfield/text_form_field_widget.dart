import 'package:deevotics_one/core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared form field used across Deevotics One.
///
/// Prefix icons are optional. Pass [prefixIcon] for fields where an icon
/// helps identify the action, such as search, date selection or email.
class TextFormFieldWidget extends StatefulWidget {
  const TextFormFieldWidget({
    super.key,
    this.labelText,
    this.hintText,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
    this.onTap,
    this.readOnly = false,
    this.controller,
    this.onFieldSubmitted,
    this.focusNode,
    this.maxLength,
    this.onChanged,
    this.prefixIcon,
    this.hasLabel = true,
    this.isRequired = false,
    this.validator,
    this.obscureText = false,
    this.autovalidateMode,
    this.enabled = true,
    this.suffixIcon,
    this.textInputAction,
    this.helperText,
    this.useAutomaticInputRules = true,
  });

  final String? labelText;
  final String? hintText;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final GestureTapCallback? onTap;
  final bool readOnly;
  final TextEditingController? controller;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final Widget? prefixIcon;
  final bool hasLabel;
  final bool isRequired;
  final String? Function(String?)? validator;
  final bool obscureText;
  final AutovalidateMode? autovalidateMode;

  final bool enabled;
  final Widget? suffixIcon;
  final TextInputAction? textInputAction;
  final String? helperText;

  /// Retains the existing phone/postal code input rules by default.
  ///
  /// Set to false when using explicit formatters and length limits, or
  /// when supporting international phone numbers and postal codes.
  final bool useAutomaticInputRules;

  @override
  State<TextFormFieldWidget> createState() => _TextFormFieldWidgetState();
}

class _TextFormFieldWidgetState extends State<TextFormFieldWidget> {
  // Local color tokens so this file can be used without changing AppColors.
  // Move these to the shared theme when standardizing other form widgets.
  static const _inputBorderColor = Color(0xFFCBD5E1);
  static const _inputBackgroundColor = Color(0xFFFFFFFF);
  static const _inputDisabledColor = Color(0xFFF1F5F9);
  static const _inputIconColor = Color(0xFF64748B);
  static const _inputHintColor = Color(0xFF64748B);

  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  void didUpdateWidget(covariant TextFormFieldWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.obscureText != widget.obscureText) {
      _obscureText = widget.obscureText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fieldText = '${widget.labelText ?? ''} ${widget.hintText ?? ''}'
        .toLowerCase();
    final maxLength = widget.maxLength ??
        (widget.useAutomaticInputRules ? _autoMaxLength(fieldText) : null);
    final inputFormatters = widget.useAutomaticInputRules
        ? _autoInputFormatters(fieldText, widget.inputFormatters)
        : widget.inputFormatters;

    final label = widget.labelText?.trim();
    final showLabel = widget.hasLabel && label != null && label.isNotEmpty;
    final maxLines = widget.obscureText ? 1 : widget.maxLines;
    final labelStyle = AppTextStyle.labelSmall
        .responsive(context)
        .medium
        .copyWith(
          color: widget.enabled
              ? AppColors.textPrimary
              : AppColors.textMuted,
        );

    final field = TextFormField(
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      controller: widget.controller,
      focusNode: widget.focusNode,
      style: _textStyle(context),
      maxLines: maxLines,
      obscureText: _obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      onTap: widget.onTap,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      decoration: InputDecoration(
        constraints: maxLines > 1
            ? null
            : const BoxConstraints(minHeight: AppSize.inputHeight),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        counterText: '',
        filled: true,
        fillColor: widget.enabled
            ? _inputBackgroundColor
            : _inputDisabledColor,
        border: _inputBorder(_inputBorderColor),
        enabledBorder: _inputBorder(_inputBorderColor),
        focusedBorder: _inputBorder(
          AppColors.primaryColor,
          width: 1.5,
        ),
        errorBorder: _inputBorder(AppColors.errorColor),
        focusedErrorBorder: _inputBorder(
          AppColors.errorColor,
          width: 1.5,
        ),
        disabledBorder: _inputBorder(_inputBorderColor),
        hintText: widget.hintText,
        hintStyle: _hintTextStyle(context),
        helperText: widget.helperText,
        helperMaxLines: 3,
        helperStyle: AppTextStyle.labelSmall
            .responsive(context)
            .regular
            .copyWith(color: AppColors.textMuted),
        errorMaxLines: 3,
        errorStyle: AppTextStyle.labelSmall
            .responsive(context)
            .regular
            .copyWith(color: AppColors.errorColor),
        prefixIcon: widget.prefixIcon,
        prefixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: AppSize.inputHeight,
        ),
        prefixIconColor: _resolveIconColor(),
        suffixIconColor: _resolveIconColor(),
        suffixIcon: widget.obscureText
            ? IconButton(
                tooltip: _obscureText ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscureText
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
                onPressed: widget.enabled
                    ? () => setState(() => _obscureText = !_obscureText)
                    : null,
              )
            : widget.suffixIcon,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          ExcludeSemantics(
            child: Text.rich(
              TextSpan(
                text: label,
                style: labelStyle,
                children: [
                  if (widget.isRequired)
                    TextSpan(
                      text: ' *',
                      style: labelStyle.copyWith(
                        color: AppColors.errorColor,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
        if (label != null && label.isNotEmpty)
          Semantics(
            label: widget.isRequired ? '$label, required' : label,
            child: field,
          )
        else
          field,
      ],
    );
  }

  OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSize.borderRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  WidgetStateColor _resolveIconColor() {
    return WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return AppColors.textMuted;
      }

      if (states.contains(WidgetState.error)) {
        return AppColors.errorColor;
      }

      if (states.contains(WidgetState.focused)) {
        return AppColors.primaryColor;
      }

      return _inputIconColor;
    });
  }

  TextStyle _hintTextStyle(BuildContext context) {
    return AppTextStyle.bodyXSmall
        .responsive(context)
        .regular
        .copyWith(color: _inputHintColor);
  }

  TextStyle _textStyle(BuildContext context) {
    return AppTextStyle.bodyXSmall
        .responsive(context)
        .medium
        .copyWith(
          color: widget.enabled
              ? AppColors.textPrimary
              : AppColors.textMuted,
        );
  }

  // Keep existing rules to avoid breaking current Indian-local forms.
  bool _isPostalField(String fieldText) {
    return fieldText.contains('pincode') ||
        fieldText.contains('postal') ||
        fieldText.contains('zip code') ||
        fieldText.contains('zip');
  }

  bool _isPhoneField(String fieldText) {
    return fieldText.contains('phone') || fieldText.contains('mobile');
  }

  int? _autoMaxLength(String fieldText) {
    if (_isPostalField(fieldText)) return 6;
    if (_isPhoneField(fieldText)) return 10;
    return null;
  }

  List<TextInputFormatter> _autoInputFormatters(
    String fieldText,
    List<TextInputFormatter>? customFormatters,
  ) {
    return [
      if (_isPhoneField(fieldText) || _isPostalField(fieldText))
        FilteringTextInputFormatter.digitsOnly,
      ...?customFormatters,
    ];
  }
}
