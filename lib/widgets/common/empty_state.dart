import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final Widget? customIcon;
  final Color? iconColor;
  final double iconSize;
  final Widget? actionButton;
  final Widget? secondaryActionButton;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final TextStyle? titleStyle;
  final TextStyle? messageStyle;
  final bool centerContent;
  final String? imagePath;
  final Widget? customImage;
  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? boxShadow;
  final double? maxWidth;
  
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox,
    this.customIcon,
    this.iconColor,
    this.iconSize = 80,
    this.actionButton,
    this.secondaryActionButton,
    this.padding = const EdgeInsets.all(32),
    this.spacing = 16,
    this.titleStyle,
    this.messageStyle,
    this.centerContent = true,
    this.imagePath,
    this.customImage,
    this.backgroundColor,
    this.borderRadius,
    this.boxShadow,
    this.maxWidth = 400,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    final effectiveIconColor = iconColor ?? theme.primaryColor.withOpacity(0.3);
    final effectiveBackgroundColor = backgroundColor ??
        (isDarkMode ? Colors.grey[900]! : Colors.grey[50]!);
    
    Widget content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth!),
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: centerContent
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            // Image ou icône
            if (customImage != null)
              customImage!
            else if (imagePath != null)
              Image.asset(
                imagePath!,
                width: iconSize,
                height: iconSize,
                color: effectiveIconColor,
              )
            else
              Icon(
                icon,
                size: iconSize,
                color: effectiveIconColor,
              ),
            
            SizedBox(height: spacing),
            
            // Titre
            Text(
              title,
              style: titleStyle ?? TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
              ),
              textAlign: centerContent ? TextAlign.center : TextAlign.left,
            ),
            
            SizedBox(height: spacing / 2),
            
            // Message
            Text(
              message,
              style: messageStyle ?? TextStyle(
                fontSize: 16,
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
              textAlign: centerContent ? TextAlign.center : TextAlign.left,
            ),
            
            // Boutons d'action
            if (actionButton != null || secondaryActionButton != null) ...[
              SizedBox(height: spacing * 1.5),
              if (actionButton != null) actionButton!,
              if (secondaryActionButton != null) ...[
                SizedBox(height: spacing / 2),
                secondaryActionButton!,
              ],
            ],
          ],
        ),
      ),
    );
    
    // Si on a un arrière-plan ou des ombres, on les applique
    if (backgroundColor != null || borderRadius != null || boxShadow != null) {
      content = Container(
        decoration: BoxDecoration(
          color: effectiveBackgroundColor,
          borderRadius: borderRadius ?? BorderRadius.circular(16),
          boxShadow: boxShadow ?? [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        margin: const EdgeInsets.all(16),
        child: content,
      );
    }
    
    return centerContent
        ? Center(child: content)
        : content;
  }
}