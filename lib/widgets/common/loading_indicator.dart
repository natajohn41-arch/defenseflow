import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  final String? message;
  final double size;
  final Color color;
  final Color? backgroundColor;
  final double strokeWidth;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final TextStyle? messageStyle;
  final bool centerInScreen;
  final String? semanticLabel;
  final bool showBackground;
  final BorderRadiusGeometry? backgroundBorderRadius;
  final List<BoxShadow>? backgroundShadow;
  final double? width;
  final double? height;
  final bool showPercentage;
  final double? percentage;
  final Color? percentageColor;
  final TextStyle? percentageStyle;
  final bool isLinear;
  final double? linearHeight;
  final Color? linearBackgroundColor;
  final BorderRadiusGeometry? linearBorderRadius;
  final Animation<Color?>? valueColor;
  
  const LoadingIndicator({
    super.key,
    this.message,
    this.size = 40,
    this.color = Colors.blue,
    this.backgroundColor,
    this.strokeWidth = 3,
    this.padding = const EdgeInsets.all(16),
    this.spacing = 16,
    this.messageStyle,
    this.centerInScreen = true,
    this.semanticLabel,
    this.showBackground = false,
    this.backgroundBorderRadius,
    this.backgroundShadow,
    this.width,
    this.height,
    this.showPercentage = false,
    this.percentage,
    this.percentageColor,
    this.percentageStyle,
    this.isLinear = false,
    this.linearHeight = 4,
    this.linearBackgroundColor,
    this.linearBorderRadius,
    this.valueColor,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    final effectiveBackgroundColor = backgroundColor ??
        (isDarkMode ? Colors.grey[900]! : Colors.white);
    
    Widget indicator = isLinear
        ? _buildLinearProgressIndicator(theme)
        : _buildCircularProgressIndicator(theme);
    
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        indicator,
        
        if (message != null) ...[
          SizedBox(height: spacing),
          Text(
            message!,
            style: messageStyle ?? TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
    
    // Ajouter un arrière-plan si demandé
    if (showBackground) {
      content = Container(
        width: width,
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: effectiveBackgroundColor,
          borderRadius: backgroundBorderRadius ?? BorderRadius.circular(12),
          boxShadow: backgroundShadow ?? [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: content,
      );
    } else if (width != null || height != null) {
      content = Container(
        width: width,
        height: height,
        padding: padding,
        child: content,
      );
    }
    
    // Centrer dans l'écran si demandé
    if (centerInScreen) {
      return Center(child: content);
    }
    
    return content;
  }
  
  Widget _buildCircularProgressIndicator(ThemeData theme) {
    if (showPercentage && percentage != null) {
      return Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: percentage! / 100,
              strokeWidth: strokeWidth,
              valueColor: valueColor ?? AlwaysStoppedAnimation<Color>(color),
              backgroundColor: linearBackgroundColor ?? theme.dividerColor,
            ),
          ),
          Text(
            '${percentage!.toStringAsFixed(0)}%',
            style: percentageStyle ?? TextStyle(
              fontSize: size * 0.25,
              fontWeight: FontWeight.bold,
              color: percentageColor ?? color,
            ),
          ),
        ],
      );
    }
    
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: valueColor ?? AlwaysStoppedAnimation<Color>(color),
        semanticsLabel: semanticLabel,
      ),
    );
  }
  
  Widget _buildLinearProgressIndicator(ThemeData theme) {
    if (showPercentage && percentage != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(
            value: percentage! / 100,
            minHeight: linearHeight,
            valueColor: valueColor ?? AlwaysStoppedAnimation<Color>(color),
            backgroundColor: linearBackgroundColor ?? theme.dividerColor,
            borderRadius: linearBorderRadius ?? BorderRadius.circular(2),
          ),
          SizedBox(height: spacing / 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                message ?? 'Chargement...',
                style: messageStyle ?? TextStyle(
                  fontSize: 12,
                  color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
                ),
              ),
              Text(
                '${percentage!.toStringAsFixed(0)}%',
                style: percentageStyle ?? TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: percentageColor ?? color,
                ),
              ),
            ],
          ),
        ],
      );
    }
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LinearProgressIndicator(
          minHeight: linearHeight,
          valueColor: valueColor ?? AlwaysStoppedAnimation<Color>(color),
          backgroundColor: linearBackgroundColor ?? theme.dividerColor,
          borderRadius: linearBorderRadius ?? BorderRadius.circular(2),
        ),
        if (message != null) ...[
          SizedBox(height: spacing / 2),
          Text(
            message!,
            style: messageStyle ?? TextStyle(
              fontSize: 12,
              color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
            ),
          ),
        ],
      ],
    );
  }
}