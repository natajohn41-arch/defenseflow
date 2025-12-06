import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? disabledColor;
  final double? width;
  final double? height;
  final double? fontSize;
  final FontWeight? fontWeight;
  final IconData? icon;
  final Widget? customIcon;
  final bool isFullWidth;
  final bool isOutlined;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;
  final double? elevation;
  final bool hasShadow;
  final String? tooltip;
  
  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.foregroundColor,
    this.disabledColor,
    this.width,
    this.height = 50,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w600,
    this.icon,
    this.customIcon,
    this.isFullWidth = false,
    this.isOutlined = false,
    this.padding,
    this.borderRadius,
    this.elevation,
    this.hasShadow = true,
    this.tooltip,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    final effectiveBackgroundColor = backgroundColor ?? theme.primaryColor;
    final effectiveForegroundColor = foregroundColor ?? Colors.white;
    final effectiveBorderRadius = borderRadius ?? BorderRadius.circular(8);
    
    Widget buttonChild = isLoading
        ? SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: isOutlined ? effectiveBackgroundColor : effectiveForegroundColor,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              if (customIcon != null) ...[
                customIcon!,
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: fontWeight,
                    color: isOutlined ? effectiveBackgroundColor : effectiveForegroundColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );
    
    Widget button = isOutlined
        ? OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: OutlinedButton.styleFrom(
              minimumSize: Size(
                isFullWidth ? double.infinity : (width ?? 0),
                height!,
              ),
              padding: padding ?? const EdgeInsets.symmetric(horizontal: 24),
              side: BorderSide(
                color: effectiveBackgroundColor,
                width: 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: effectiveBorderRadius,
              ),
              backgroundColor: Colors.transparent,
              foregroundColor: effectiveBackgroundColor,
              disabledForegroundColor: disabledColor ?? Colors.grey,
            ),
            child: buttonChild,
          )
        : ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(
                isFullWidth ? double.infinity : (width ?? 0),
                height!,
              ),
              padding: padding ?? const EdgeInsets.symmetric(horizontal: 24),
              backgroundColor: effectiveBackgroundColor,
              foregroundColor: effectiveForegroundColor,
              disabledBackgroundColor: disabledColor ?? Colors.grey[300],
              disabledForegroundColor: Colors.grey[500],
              elevation: hasShadow ? (elevation ?? 2) : 0,
              shape: RoundedRectangleBorder(
                borderRadius: effectiveBorderRadius,
              ),
              shadowColor: hasShadow ? Colors.black12 : Colors.transparent,
            ),
            child: buttonChild,
          );
    
    if (tooltip != null && !isLoading) {
      button = Tooltip(
        message: tooltip!,
        child: button,
      );
    }
    
    return button;
  }
}