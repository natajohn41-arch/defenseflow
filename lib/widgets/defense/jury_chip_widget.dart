import 'package:flutter/material.dart';
import '../../../models/jury.dart';
import '../../../theme/color_palette.dart';
import '../../../theme/text_styles.dart';
import '../../../theme/dimens.dart';

class JuryChipWidget extends StatelessWidget {
  final Jury jury;
  final bool isPresident;
  final bool isRemovable;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final double? size;
  final Color? backgroundColor;
  final Color? presidentColor;
  final bool showRole;
  final bool showTitle;
  final bool compact;

  const JuryChipWidget({
    super.key,
    required this.jury,
    this.isPresident = false,
    this.isRemovable = false,
    this.onTap,
    this.onRemove,
    this.size,
    this.backgroundColor,
    this.presidentColor,
    this.showRole = true,
    this.showTitle = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _buildCompactChip(context);
    }
    return _buildFullChip(context);
  }

  Widget _buildFullChip(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final effectiveBackgroundColor = isPresident
        ? (presidentColor ?? theme.primaryColor)
        : (backgroundColor ?? (isDarkMode ? Colors.grey[800]! : Colors.grey[100]!));

    final textColor = isPresident ? Colors.white : (isDarkMode ? Colors.white : Colors.black87);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: effectiveBackgroundColor,
          borderRadius: BorderRadius.circular(Dimens.cardRadius),
          border: Border.all(
            color: isPresident
                ? theme.primaryColor.withOpacity(0.5)
                : Colors.transparent,
            width: isPresident ? 1.5 : 0,
          ),
          boxShadow: isPresident
              ? [
                  BoxShadow(
                    color: theme.primaryColor.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar avec initiales
            Container(
              width: size ?? 40,
              height: size ?? 40,
              decoration: BoxDecoration(
                color: isPresident
                    ? Colors.white.withOpacity(0.2)
                    : theme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  _getInitials(),
                  style: TextStyle(
                    color: isPresident ? Colors.white : theme.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: (size ?? 40) * 0.35,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Informations du jury
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom
                  Text(
                    jury.fullName,
                    style: TextStyles.body1.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Rôle
                  if (showRole) ...[
                    const SizedBox(height: 2),
                    Text(
                      isPresident ? 'Président(e)' : 'Examinateur/trice',
                      style: TextStyles.caption.copyWith(
                        color: textColor.withOpacity(0.8),
                      ),
                    ),
                  ],

                  // Titre académique
                  if (showTitle && jury.title != null && jury.title!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      jury.title!,
                      style: TextStyles.caption.copyWith(
                        color: textColor.withOpacity(0.6),
                        fontSize: 11,
                      ),
                    ),
                  ],

                  // Spécialité
                  if (jury.speciality != null && jury.speciality!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 4,
                      children: [
                        for (final speciality in jury.speciality!.split(',').take(2))
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(isPresident ? 0.2 : 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              speciality.trim(),
                              style: TextStyle(
                                fontSize: 10,
                                color: textColor.withOpacity(0.8),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Bouton de suppression
            if (isRemovable && onRemove != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: Colors.red,
                  ),
                ),
              ),
            ],

            // Indicateur de président
            if (isPresident && !isRemovable) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.star,
                color: Colors.yellow,
                size: 16,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompactChip(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isPresident
            ? theme.primaryColor.withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPresident
              ? theme.primaryColor
              : Colors.grey.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isPresident ? theme.primaryColor : Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                _getInitials(),
                style: TextStyle(
                  color: isPresident ? Colors.white : Colors.grey[700],
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            _getDisplayName(),
            style: TextStyles.caption.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isPresident) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.star,
              size: 12,
              color: theme.primaryColor,
            ),
          ],
        ],
      ),
    );
  }

  String _getInitials() {
    if (jury.firstName.isEmpty && jury.lastName.isEmpty) {
      return 'JD';
    }
    
    final firstInitial = jury.firstName.isNotEmpty ? jury.firstName[0] : '';
    final lastInitial = jury.lastName.isNotEmpty ? jury.lastName[0] : '';
    
    return '${firstInitial.toUpperCase()}${lastInitial.toUpperCase()}';
  }

  String _getDisplayName() {
    if (jury.firstName.isEmpty && jury.lastName.isEmpty) {
      return 'Jury';
    }
    
    // Pour la vue compacte, utiliser juste le prénom ou le nom de famille
    if (jury.firstName.isNotEmpty) {
      return jury.firstName.split(' ').first;
    }
    
    return jury.lastName.split(' ').first;
  }
}