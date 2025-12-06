import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String labelText;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final void Function(String)? onChanged;
  final void Function()? onTap;
  final void Function(String)? onSubmitted;
  final void Function()? onEditingComplete;
  final String? Function(String?)? validator;
  final TextAlign textAlign;
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? border;
  final InputBorder? enabledBorder;
  final InputBorder? focusedBorder;
  final InputBorder? errorBorder;
  final InputBorder? disabledBorder;
  final Color? fillColor;
  final bool filled;
  final bool expands;
  final String? counterText;
  final TextStyle? labelStyle;
  final TextStyle? hintStyle;
  final TextStyle? errorStyle;
  final TextStyle? helperStyle;
  final bool showCursor;
  final bool autocorrect;
  final bool enableSuggestions;
  final SmartDashesType? smartDashesType;
  final SmartQuotesType? smartQuotesType;
  final bool enableInteractiveSelection;
  final TextSelectionControls? selectionControls;
  final Iterable<String>? autofillHints;
  final ScrollPhysics? scrollPhysics;
  final bool enableIMEPersonalizedLearning;
  final MouseCursor? mouseCursor;
  final bool? showErrorBorder;
  final InputCounterWidgetBuilder? buildCounter;
  
  const CustomTextField({
    super.key,
    this.controller,
    required this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.focusNode,
    this.onChanged,
    this.onTap,
    this.onSubmitted,
    this.onEditingComplete,
    this.validator,
    this.textAlign = TextAlign.start,
    this.contentPadding,
    this.border,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.disabledBorder,
    this.fillColor,
    this.filled = true,
    this.expands = false,
    this.counterText,
    this.labelStyle,
    this.hintStyle,
    this.errorStyle,
    this.helperStyle,
    this.showCursor = true,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.smartDashesType,
    this.smartQuotesType,
    this.enableInteractiveSelection = true,
    this.selectionControls,
    this.autofillHints,
    this.scrollPhysics,
    this.enableIMEPersonalizedLearning = true,
    this.mouseCursor,
    this.showErrorBorder = true,
    this.buildCounter,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    final effectiveBorder = border ?? OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        color: isDarkMode ? Colors.grey[600]! : Colors.grey[400]!,
        width: 1,
      ),
    );
    
    final effectiveEnabledBorder = enabledBorder ?? OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        color: isDarkMode ? Colors.grey[600]! : Colors.grey[400]!,
        width: 1,
      ),
    );
    
    final effectiveFocusedBorder = focusedBorder ?? OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        color: theme.primaryColor,
        width: 2,
      ),
    );
    
    final effectiveErrorBorder = errorBorder ?? OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(
        color: Colors.red,
        width: 2,
      ),
    );
    
    final effectiveDisabledBorder = disabledBorder ?? OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
        width: 1,
      ),
    );
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              labelText,
              style: labelStyle ?? TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: isDarkMode ? Colors.grey[300] : Colors.black87,
              ),
            ),
          ),
        
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          maxLines: maxLines,
          minLines: minLines,
          maxLength: maxLength,
          enabled: enabled,
          readOnly: readOnly,
          autofocus: autofocus,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          focusNode: focusNode,
          onChanged: onChanged,
          onTap: onTap,
          onFieldSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          validator: validator,
          textAlign: textAlign,
          showCursor: showCursor,
          autocorrect: autocorrect,
          enableSuggestions: enableSuggestions,
          smartDashesType: smartDashesType,
          smartQuotesType: smartQuotesType,
          enableInteractiveSelection: enableInteractiveSelection,
          selectionControls: selectionControls,
          autofillHints: autofillHints,
          scrollPhysics: scrollPhysics,
          enableIMEPersonalizedLearning: enableIMEPersonalizedLearning,
          mouseCursor: mouseCursor,
          buildCounter: buildCounter,
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            helperText: helperText,
            errorText: errorText,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            contentPadding: contentPadding ?? const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: effectiveBorder,
            enabledBorder: effectiveEnabledBorder,
            focusedBorder: effectiveFocusedBorder,
            errorBorder: showErrorBorder! ? effectiveErrorBorder : effectiveEnabledBorder,
            disabledBorder: effectiveDisabledBorder,
            filled: filled,
            fillColor: fillColor ?? (isDarkMode ? Colors.grey[800]! : Colors.grey[50]!),
            errorStyle: errorStyle ?? TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
            helperStyle: helperStyle ?? TextStyle(
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              fontSize: 12,
            ),
            hintStyle: hintStyle ?? TextStyle(
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              fontSize: 16,
            ),
            counterText: counterText,
          ),
          expands: expands,
        ),
      ],
    );
  }
}