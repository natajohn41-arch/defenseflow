import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final Widget? leading;
  final Color? backgroundColor;
  final Color? titleColor;
  final Color? iconColor;
  final double elevation;
  final bool centerTitle;
  final double? titleSpacing;
  final TextStyle? titleStyle;
  final bool automaticallyImplyLeading;
  final double? toolbarHeight;
  
  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBackButton = true,
    this.onBackPressed,
    this.leading,
    this.backgroundColor,
    this.titleColor,
    this.iconColor,
    this.elevation = 0,
    this.centerTitle = true,
    this.titleSpacing,
    this.titleStyle,
    this.automaticallyImplyLeading = true,
    this.toolbarHeight,
  });
  
  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight ?? kToolbarHeight);
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    return AppBar(
      title: Text(
        title,
        style: titleStyle ?? TextStyle(
          color: titleColor ?? (isDarkMode ? Colors.white : Colors.black87),
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
      leading: _buildLeading(context),
      actions: actions,
      backgroundColor: backgroundColor ?? theme.primaryColor,
      elevation: elevation,
      centerTitle: centerTitle,
      titleSpacing: titleSpacing,
      automaticallyImplyLeading: automaticallyImplyLeading,
      iconTheme: IconThemeData(
        color: iconColor ?? (isDarkMode ? Colors.white : Colors.black87),
      ),
      toolbarHeight: toolbarHeight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(8),
        ),
      ),
    );
  }
  
  Widget? _buildLeading(BuildContext context) {
    if (!showBackButton) return leading;
    
    if (leading != null) return leading;
    
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: onBackPressed ?? () {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      },
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    );
  }
}