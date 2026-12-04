import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../utils/validators.dart';
import 'app_fonts.dart';
import 'app_text_themes.dart';

/// Unified reusable dropdown field powered by `dropdown_button2`.
///
/// Optimizations & enhancements:
/// - Generic `<T>` support (defaults seamlessly to `String` when `List<String>` is passed,
///   while also supporting IDs/models via optional [itemLabelBuilder]).
/// - Uses `Text.rich` so centralized `Product Sans` & accessibility scaling apply natively.
/// - Uses centralized [AppColors], [AppTextThemes], [AppSizes], and [AppPadding].
class AppDropdown<T> extends StatefulWidget {
  final String? label;
  final Widget? prefixIcon;
  final String hintText;
  final T? value;
  final List<T> items;
  final String Function(T item)? itemLabelBuilder;
  final ValueChanged<T?>? onChanged;
  final String? helperText;
  final String? Function(T?)? validator;
  final AutovalidateMode autovalidateMode;
  final double borderRadius;
  final bool enabled;
  final bool isRequired;

  const AppDropdown({
    super.key,
    this.label,
    required this.hintText,
    required this.value,
    required this.items,
    required this.onChanged,
    this.itemLabelBuilder,
    this.prefixIcon,
    this.helperText,
    this.validator,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.borderRadius = AppSizes.borderRadiusMd,
    this.enabled = true,
    this.isRequired = false,
  });

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  late final ValueNotifier<T?> _selectedNotifier;

  T? get _validValue {
    return widget.value != null && widget.items.contains(widget.value)
        ? widget.value
        : null;
  }

  String _displayLabel(T item) {
    if (widget.itemLabelBuilder != null) {
      return widget.itemLabelBuilder!(item);
    }
    return item.toString();
  }

  @override
  void initState() {
    super.initState();
    _selectedNotifier = ValueNotifier<T?>(_validValue);
  }

  @override
  void didUpdateWidget(covariant AppDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newValue = _validValue;
    if (_selectedNotifier.value != newValue) {
      _selectedNotifier.value = newValue;
    }
  }

  @override
  void dispose() {
    _selectedNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text.rich(
            TextSpan(
              text: widget.label,
              style: AppTextThemes.labelMedium,
              children: [
                if (widget.isRequired)
                  TextSpan(
                    text: ' *',
                    style: AppTextThemes.labelMedium.copyWith(
                      color: AppColors.error,
                      fontWeight: AppFonts.bold,
                    ),
                  ),
              ],
            ),
          ),
          AppSizes.heightSpace6,
        ],
        DropdownButtonFormField2<T>(
          isExpanded: true,
          valueListenable: _selectedNotifier,
          autovalidateMode: widget.autovalidateMode,
          hint: Text(
            widget.hintText,
            overflow: TextOverflow.ellipsis,
            style: AppTextThemes.bodyMedium.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          items: widget.items.map((T item) {
            return DropdownItem<T>(
              value: item,
              child: Text(
                _displayLabel(item),
                overflow: TextOverflow.ellipsis,
                style: AppTextThemes.titleMedium.copyWith(
                  fontSize: AppSizes.size14,
                ),
              ),
            );
          }).toList(),
          onChanged: widget.enabled
              ? (T? newValue) {
                  _selectedNotifier.value = newValue;
                  widget.onChanged?.call(newValue);
                }
              : null,
          validator: widget.validator ??
              (widget.isRequired
                  ? (T? val) =>
                      val == null ? 'Please select ${widget.label ?? 'an option'}' : null
                  : null),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              color: AppColors.white,
              border: Border.all(color: AppColors.border),
            ),
            offset: const Offset(0, 4),
            elevation: 6,
          ),
          menuItemStyleData: MenuItemStyleData(
            padding: AppPadding.symmetric(horizontal: AppSizes.size16),
          ),
          decoration: InputDecoration(
            prefixIcon: widget.prefixIcon,
            helperText: widget.helperText,
            helperStyle: AppTextThemes.bodySmall,
            contentPadding: AppPadding.symmetric(
              horizontal: AppSizes.size16,
              vertical: AppSizes.size12,
            ),
            filled: true,
            fillColor:
                widget.enabled ? AppColors.fieldFill : AppColors.surfaceSubtle,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: AppColors.border,
                width: AppSizes.borderWidth,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: AppColors.border,
                width: AppSizes.borderWidth,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: AppColors.primaryYellowBorder,
                width: AppSizes.borderWidthFocused,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: AppSizes.borderWidth,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: AppSizes.borderWidthFocused,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: const BorderSide(
                color: AppColors.border,
                width: AppSizes.borderWidth,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum AppFieldType { text, password, email, phone, number, multiline, date }

/// Unified reusable text input field supporting standard & pill styles,
/// password visibility toggling, smart keyboard/formatter presets, and validation.
class AppTextField extends StatefulWidget {
  final String? label;
  final String hintText;
  final TextEditingController controller;
  final bool obscure;
  final bool readOnly;
  final String? Function(String?)? validator;
  final AutovalidateMode autovalidateMode;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onEditingComplete;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final bool enabled;
  final String? helperText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final AppFieldType fieldType;
  final List<TextInputFormatter>? inputFormatters;
  final bool isRequired;
  final double borderRadius;
  final Color borderColor;
  final EdgeInsetsGeometry? contentPadding;
  final bool enableShadow;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.label,
    this.obscure = false,
    this.readOnly = false,
    this.validator,
    this.helperText,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.keyboardType,
    this.onChanged,
    this.onFieldSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.focusNode,
    this.textInputAction,
    this.maxLines = 1,
    this.enabled = true,
    this.prefixIcon,
    this.suffixIcon,
    this.fieldType = AppFieldType.text,
    this.inputFormatters,
    this.isRequired = false,
    this.borderRadius = AppSizes.borderRadiusMd,
    this.borderColor = AppColors.border,
    this.contentPadding,
    this.enableShadow = false,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscureText;

  bool get _isPasswordField =>
      widget.fieldType == AppFieldType.password || widget.obscure;

  @override
  void initState() {
    super.initState();
    _obscureText = _isPasswordField;
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasPassword =
        oldWidget.fieldType == AppFieldType.password || oldWidget.obscure;
    if (wasPassword != _isPasswordField) {
      _obscureText = _isPasswordField;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isReadOnly =
        widget.readOnly || widget.fieldType == AppFieldType.date;

    Widget field = TextFormField(
      controller: widget.controller,
      obscureText: _obscureText,
      readOnly: isReadOnly,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      keyboardType: _keyboardType(),
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      onEditingComplete: widget.onEditingComplete,
      onTap: widget.enabled ? widget.onTap : null,
      focusNode: widget.focusNode,
      textInputAction: _textInputAction(),
      maxLines: _isPasswordField ? 1 : widget.maxLines,
      inputFormatters: _inputFormatters(),
      validator: _validator(),
      style: AppTextThemes.titleMedium.copyWith(fontSize: AppSizes.size14),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: AppTextThemes.bodyMedium.copyWith(
          fontSize: AppSizes.size14,
          color: AppColors.textMuted,
        ),
        contentPadding: widget.contentPadding ??
            AppPadding.symmetric(
              horizontal: AppSizes.size16,
              vertical: AppSizes.size16,
            ),
        prefixIcon: widget.prefixIcon != null
            ? Padding(
                padding: AppPadding.only(
                  left: AppSizes.size16,
                  right: AppSizes.size12,
                ),
                child: widget.prefixIcon,
              )
            : null,
        prefixIconConstraints:
            widget.prefixIcon != null ? const BoxConstraints(minWidth: 46) : null,
        suffixIcon: _isPasswordField
            ? Padding(
                padding: AppPadding.only(right: AppSizes.size6),
                child: IconButton(
                  tooltip: _obscureText ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscureText
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: AppSizes.size20,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                ),
              )
            : widget.suffixIcon,
        filled: true,
        fillColor:
            widget.enabled ? AppColors.fieldFill : AppColors.surfaceSubtle,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: BorderSide(color: widget.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: BorderSide(color: widget.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: const BorderSide(
            color: AppColors.primaryYellowBorder,
            width: AppSizes.borderWidthFocused,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: AppSizes.borderWidth,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: AppSizes.borderWidthFocused,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: BorderSide(color: widget.borderColor),
        ),
      ),
    );

    if (widget.enableShadow) {
      field = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.03),
              blurRadius: AppSizes.size14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: field,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text.rich(
            TextSpan(
              text: widget.label,
              style: AppTextThemes.labelMedium.copyWith(letterSpacing: 0.3),
              children: [
                if (widget.isRequired)
                  TextSpan(
                    text: ' *',
                    style: AppTextThemes.labelMedium.copyWith(
                      color: AppColors.error,
                      fontWeight: AppFonts.bold,
                    ),
                  ),
              ],
            ),
          ),
          AppSizes.heightSpace8,
        ],
        field,
        if (widget.helperText?.trim().isNotEmpty ?? false) ...[
          AppSizes.heightSpace4,
          Text(widget.helperText!, style: AppTextThemes.bodySmall),
        ],
      ],
    );
  }

  List<TextInputFormatter>? _inputFormatters() {
    if (widget.inputFormatters != null) {
      return widget.inputFormatters;
    }
    switch (widget.fieldType) {
      case AppFieldType.phone:
        return [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s()]')),
          LengthLimitingTextInputFormatter(20),
        ];
      case AppFieldType.number:
        return [FilteringTextInputFormatter.digitsOnly];
      default:
        return null;
    }
  }

  String? Function(String?)? _validator() {
    if (widget.validator != null) {
      return widget.validator;
    }
    switch (widget.fieldType) {
      case AppFieldType.email:
        return AppValidators.email;
      case AppFieldType.phone:
        return (String? val) {
          if (widget.isRequired && (val == null || val.trim().isEmpty)) {
            return 'Phone number is required';
          }
          return AppValidators.optionalPhone(val);
        };
      default:
        if (widget.isRequired) {
          return (String? val) {
            if (val == null || val.trim().isEmpty) {
              return '${widget.label ?? 'This field'} is required';
            }
            return null;
          };
        }
        return null;
    }
  }

  TextInputType _keyboardType() {
    if (widget.keyboardType != null) {
      return widget.keyboardType!;
    }
    switch (widget.fieldType) {
      case AppFieldType.email:
        return TextInputType.emailAddress;
      case AppFieldType.phone:
        return TextInputType.phone;
      case AppFieldType.number:
        return TextInputType.number;
      case AppFieldType.multiline:
        return TextInputType.multiline;
      case AppFieldType.date:
        return TextInputType.none;
      default:
        return TextInputType.text;
    }
  }

  TextInputAction? _textInputAction() {
    if (widget.textInputAction != null) {
      return widget.textInputAction;
    }
    if (widget.fieldType == AppFieldType.multiline) {
      return TextInputAction.newline;
    }
    return TextInputAction.next;
  }
}
