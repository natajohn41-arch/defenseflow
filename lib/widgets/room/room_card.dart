import 'package:flutter/material.dart';
import '../../models/room.dart';
import 'equipment_chip.dart';

class RoomCard extends StatelessWidget {
  final Room room;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleAvailability;
  final VoidCallback? onBook;
  final bool showEquipment;
  final bool showActions;
  final bool compact;
  final bool selected;
  final Color? backgroundColor;
  final double? elevation;
  final EdgeInsetsGeometry? margin;
  final BorderRadiusGeometry? borderRadius;
  final bool showStatusBadge;
  final bool showRoomType;
  final Widget? customTrailing;
  
  const RoomCard({
    super.key,
    required this.room,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onToggleAvailability,
    this.onBook,
    this.showEquipment = true,
    this.showActions = true,
    this.compact = false,
    this.selected = false,
    this.backgroundColor,
    this.elevation,
    this.margin,
    this.borderRadius,
    this.showStatusBadge = true,
    this.showRoomType = true,
    this.customTrailing,
  });
  
  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _buildCompactCard(context);
    }
    return _buildFullCard(context);
  }
  
  Widget _buildFullCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    return Card(
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      elevation: elevation ?? 2,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(12),
        side: selected
            ? BorderSide(color: theme.primaryColor, width: 2)
            : BorderSide.none,
      ),
      color: backgroundColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius ?? BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec nom et statut
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icone de type de salle
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: room.type.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      room.type.icon,
                      size: 30,
                      color: room.type.color,
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Informations principales
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                room.fullName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            
                            // Badge de statut
                            if (showStatusBadge)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: room.status.color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: room.status.color.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      room.status.icon,
                                      size: 12,
                                      color: room.status.color,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      room.status.displayName,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: room.status.color,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        
                        const SizedBox(height: 4),
                        
                        // Type de salle
                        if (showRoomType)
                          Text(
                            room.type.displayName,
                            style: TextStyle(
                              color: theme.primaryColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        
                        // Localisation
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                room.location,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Capacité et surface
              Row(
                children: [
                  _buildInfoChip(
                    icon: Icons.people,
                    text: '${room.capacity} places',
                    color: Colors.blue,
                  ),
                  
                  const SizedBox(width: 8),
                  
                  if (room.area != null)
                    _buildInfoChip(
                      icon: Icons.square_foot,
                      text: '${room.area!.toStringAsFixed(1)} m²',
                      color: Colors.green,
                    ),
                  
                  const Spacer(),
                  
                  // Bouton de réservation rapide
                  if (onBook != null && room.canBeBooked)
                    ElevatedButton.icon(
                      onPressed: onBook,
                      icon: const Icon(Icons.book, size: 16),
                      label: const Text('Réserver'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                ],
              ),
              
              // Équipement
              if (showEquipment && room.equipment.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Équipement :',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                EquipmentChipList(
                  equipmentList: room.equipment,
                  dense: true,
                  spacing: 6,
                  runSpacing: 6,
                  maxItems: 5,
                  overflowIndicator: room.equipment.length > 5
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '+${room.equipment.length - 5}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        )
                      : null,
                ),
              ],
              
              // Actions
              if (showActions) ...[
                const SizedBox(height: 16),
                _buildActionButtons(context),
              ],
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildCompactCard(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: margin ?? const EdgeInsets.only(bottom: 8),
      elevation: elevation ?? 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: selected
            ? BorderSide(color: theme.primaryColor, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Indicateur de disponibilité
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: room.isAvailable ? Colors.green : Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              
              // Informations principales
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Row(
                      children: [
                        Icon(
                          room.type.icon,
                          size: 12,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          room.type.displayName,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.people,
                          size: 12,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${room.capacity}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Trailing personnalisé ou chevron
              customTrailing ??
                  Icon(
                    Icons.chevron_right,
                    color: theme.disabledColor,
                  ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildInfoChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        // Bouton de disponibilité
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onToggleAvailability,
            icon: Icon(
              room.isAvailable ? Icons.block : Icons.check_circle,
              size: 16,
            ),
            label: Text(
              room.isAvailable ? 'Rendre indisponible' : 'Rendre disponible',
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(40),
            ),
          ),
        ),
        
        const SizedBox(width: 8),
        
        // Menu d'actions
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) => _handleAction(context, value),
          itemBuilder: (context) => [
            if (onEdit != null)
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 18),
                    SizedBox(width: 8),
                    Text('Modifier'),
                  ],
                ),
              ),
            if (onBook != null && room.canBeBooked)
              const PopupMenuItem(
                value: 'book',
                child: Row(
                  children: [
                    Icon(Icons.book, size: 18),
                    SizedBox(width: 8),
                    Text('Réserver'),
                  ],
                ),
              ),
            const PopupMenuItem(
              value: 'view',
              child: Row(
                children: [
                  Icon(Icons.visibility, size: 18),
                  SizedBox(width: 8),
                  Text('Voir détails'),
                ],
              ),
            ),
            if (onDelete != null)
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Supprimer', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
  
  void _handleAction(BuildContext context, String action) {
    switch (action) {
      case 'edit':
        onEdit?.call();
        break;
      case 'book':
        onBook?.call();
        break;
      case 'view':
        onTap?.call();
        break;
      case 'delete':
        _showDeleteConfirmation(context);
        break;
    }
  }
  
  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la salle'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer la salle ${room.name} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              onDelete?.call();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}