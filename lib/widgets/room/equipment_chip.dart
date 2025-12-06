import 'package:flutter/material.dart';

class EquipmentChip extends StatelessWidget {
  final String equipment;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final bool showRemoveButton;
  final bool selected;
  final Color? customColor;
  final IconData? customIcon;
  final bool showIcon;
  final double? size;
  final TextStyle? labelStyle;
  final EdgeInsetsGeometry? padding;
  final bool dense;
  final String? tooltip;
  
  const EquipmentChip({
    super.key,
    required this.equipment,
    this.onTap,
    this.onRemove,
    this.showRemoveButton = false,
    this.selected = false,
    this.customColor,
    this.customIcon,
    this.showIcon = true,
    this.size,
    this.labelStyle,
    this.padding,
    this.dense = false,
    this.tooltip,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    final effectiveColor = customColor ?? _getEquipmentColor(equipment);
    final effectiveIcon = customIcon ?? _getEquipmentIcon(equipment);
    final effectiveText = _getEquipmentText(equipment);
    
    Widget chip = Container(
      decoration: BoxDecoration(
        color: selected 
            ? effectiveColor
            : effectiveColor.withOpacity(isDarkMode ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected
              ? effectiveColor
              : effectiveColor.withOpacity(isDarkMode ? 0.3 : 0.2),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(
            horizontal: dense ? 8 : 12,
            vertical: dense ? 4 : 6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icone
              if (showIcon)
                Container(
                  width: size ?? 20,
                  height: size ?? 20,
                  margin: EdgeInsets.only(right: dense ? 4 : 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white
                        : effectiveColor.withOpacity(isDarkMode ? 0.3 : 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    effectiveIcon,
                    size: (size ?? 20) * 0.6,
                    color: selected ? effectiveColor : effectiveColor,
                  ),
                ),
              
              // Texte
              Text(
                effectiveText,
                style: labelStyle ?? TextStyle(
                  fontSize: dense ? 12 : 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected ? Colors.white : effectiveColor,
                ),
              ),
              
              // Bouton de suppression
              if (showRemoveButton && onRemove != null) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: 12,
                      color: Colors.red,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    
    // Ajouter un tooltip si spécifié
    if (tooltip != null) {
      chip = Tooltip(
        message: tooltip!,
        child: chip,
      );
    }
    
    return chip;
  }
  
  // Méthode d'extension pour les couleurs d'équipement
  Color _getEquipmentColor(String equipment) {
    final eq = equipment.toLowerCase().trim();
    
    if (eq.contains('projecteur') || eq.contains('projector') || eq.contains('vidéoprojecteur')) {
      return Colors.blue;
    } else if (eq.contains('ordinateur') || eq.contains('computer') || eq.contains('pc')) {
      return Colors.green;
    } else if (eq.contains('tableau') || eq.contains('board') || eq.contains('whiteboard')) {
      return Colors.orange;
    } else if (eq.contains('audio') || eq.contains('sound') || eq.contains('son') || eq.contains('micro')) {
      return Colors.purple;
    } else if (eq.contains('wifi') || eq.contains('internet') || eq.contains('réseau')) {
      return Colors.teal;
    } else if (eq.contains('climatisation') || eq.contains('air conditionné') || eq.contains('ventilation')) {
      return Colors.cyan;
    } else if (eq.contains('écran') || eq.contains('screen') || eq.contains('moniteur')) {
      return Colors.indigo;
    } else if (eq.contains('prises') || eq.contains('prise') || eq.contains('électricité') || eq.contains('power')) {
      return Colors.amber;
    } else if (eq.contains('webcam') || eq.contains('caméra') || eq.contains('camera')) {
      return Colors.pink;
    } else {
      return Colors.grey;
    }
  }
  
  // Méthode d'extension pour les icônes d'équipement
  IconData _getEquipmentIcon(String equipment) {
    final eq = equipment.toLowerCase().trim();
    
    if (eq.contains('projecteur') || eq.contains('projector') || eq.contains('vidéoprojecteur')) {
      return Icons.videocam;
    } else if (eq.contains('ordinateur') || eq.contains('computer') || eq.contains('pc')) {
      return Icons.computer;
    } else if (eq.contains('tableau') || eq.contains('board') || eq.contains('whiteboard')) {
      return Icons.rectangle;
    } else if (eq.contains('audio') || eq.contains('sound') || eq.contains('son')) {
      return Icons.volume_up;
    } else if (eq.contains('micro') || eq.contains('microphone')) {
      return Icons.mic;
    } else if (eq.contains('wifi') || eq.contains('internet') || eq.contains('réseau')) {
      return Icons.wifi;
    } else if (eq.contains('climatisation') || eq.contains('air conditionné') || eq.contains('ventilation')) {
      return Icons.ac_unit;
    } else if (eq.contains('écran') || eq.contains('screen') || eq.contains('moniteur')) {
      return Icons.tv;
    } else if (eq.contains('prises') || eq.contains('prise') || eq.contains('électricité') || eq.contains('power')) {
      return Icons.power;
    } else if (eq.contains('webcam') || eq.contains('caméra') || eq.contains('camera')) {
      return Icons.videocam;
    } else if (eq.contains('document') || eq.contains('paper') || eq.contains('documentation')) {
      return Icons.description;
    } else if (eq.contains('table') || eq.contains('bureau') || eq.contains('desk')) {
      return Icons.table_chart;
    } else if (eq.contains('chaise') || eq.contains('seat') || eq.contains('siège')) {
      return Icons.chair;
    } else {
      return Icons.devices_other;
    }
  }
  
  // Méthode d'extension pour le texte d'équipement
  String _getEquipmentText(String equipment) {
    final eq = equipment.toLowerCase().trim();
    
    if (eq.contains('projecteur') || eq.contains('projector') || eq.contains('vidéoprojecteur')) {
      return 'Projecteur';
    } else if (eq.contains('ordinateur') || eq.contains('computer') || eq.contains('pc')) {
      return 'Ordinateur';
    } else if (eq.contains('tableau') || eq.contains('board') || eq.contains('whiteboard')) {
      return 'Tableau';
    } else if (eq.contains('audio') || eq.contains('sound') || eq.contains('son')) {
      return 'Système audio';
    } else if (eq.contains('micro') || eq.contains('microphone')) {
      return 'Microphone';
    } else if (eq.contains('wifi') || eq.contains('internet') || eq.contains('réseau')) {
      return 'WiFi';
    } else if (eq.contains('climatisation') || eq.contains('air conditionné') || eq.contains('ventilation')) {
      return 'Climatisation';
    } else if (eq.contains('écran') || eq.contains('screen') || eq.contains('moniteur')) {
      return 'Écran';
    } else if (eq.contains('prises') || eq.contains('prise') || eq.contains('électricité') || eq.contains('power')) {
      return 'Prises électriques';
    } else if (eq.contains('webcam') || eq.contains('caméra') || eq.contains('camera')) {
      return 'Webcam';
    } else {
      return equipment;
    }
  }
}

// Widget pour afficher une liste d'équipements
class EquipmentChipList extends StatelessWidget {
  final List<String> equipmentList;
  final Function(String)? onRemove;
  final bool showRemoveButtons;
  final bool wrap;
  final double spacing;
  final double runSpacing;
  final Widget? emptyState;
  final TextStyle? labelStyle;
  final bool dense;
  final int? maxItems;
  final Widget? overflowIndicator;
  
  const EquipmentChipList({
    super.key,
    required this.equipmentList,
    this.onRemove,
    this.showRemoveButtons = false,
    this.wrap = true,
    this.spacing = 4,
    this.runSpacing = 4,
    this.emptyState,
    this.labelStyle,
    this.dense = false,
    this.maxItems,
    this.overflowIndicator,
  });
  
  @override
  Widget build(BuildContext context) {
    if (equipmentList.isEmpty) {
      return emptyState ?? _buildEmptyState();
    }
    
    final effectiveList = maxItems != null && equipmentList.length > maxItems!
        ? equipmentList.sublist(0, maxItems!)
        : equipmentList;
    
    final hasOverflow = maxItems != null && equipmentList.length > maxItems!;
    
    final chips = effectiveList.map((equipment) {
      return EquipmentChip(
        equipment: equipment,
        onRemove: onRemove != null ? () => onRemove!(equipment) : null,
        showRemoveButton: showRemoveButtons,
        dense: dense,
        labelStyle: labelStyle,
      );
    }).toList();
    
    if (hasOverflow && overflowIndicator != null) {
      chips.add(overflowIndicator!);
    }
    
    if (wrap) {
      return Wrap(
        spacing: spacing,
        runSpacing: runSpacing,
        children: chips,
      );
    } else {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: chips,
        ),
      );
    }
  }
  
  Widget _buildEmptyState() {
    return const Text(
      'Aucun équipement',
      style: TextStyle(
        color: Colors.grey,
        fontStyle: FontStyle.italic,
      ),
    );
  }
}