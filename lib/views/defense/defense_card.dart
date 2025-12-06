import 'package:flutter/material.dart';
import '../../models/defense.dart';

class DefenseCard extends StatelessWidget {
  final Defense defense;
  final VoidCallback onTap;
  final bool showStudentInfo;
  final bool showRoomInfo;
  final bool showStatusChip;

  const DefenseCard({
    Key? key,
    required this.defense,
    required this.onTap,
    this.showStudentInfo = true,
    this.showRoomInfo = true,
    this.showStatusChip = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.dividerColor.withOpacity(0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec titre et statut
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    defense.thesisTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (showStatusChip)
                  Chip(
                    label: Text(
                      defense.statusText,
                      style: const TextStyle(fontSize: 12, color: Colors.white),
                    ),
                    backgroundColor: defense.status.color,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Informations de base
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                ),
                const SizedBox(width: 8),
                Text(
                  '${defense.formattedTime} • ${defense.duration} min',
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Text(
                  defense.formattedDate,
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Informations optionnelles
            if (showStudentInfo)
              _buildInfoRow(
                icon: Icons.person,
                text: 'Étudiant: ${defense.studentId ?? 'Non assigné'}',
              ),
            
            if (showRoomInfo && defense.roomId != null)
              _buildInfoRow(
                icon: Icons.meeting_room,
                text: 'Salle: ${defense.roomId}',
              ),
            
            if (defense.defenseType.isNotEmpty)
              _buildInfoRow(
                icon: Icons.school,
                text: 'Type: ${defense.defenseType}',
              ),
            
            // Indicateur si c'est aujourd'hui
            if (defense.isToday)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Aujourd\'hui',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoRow({required IconData icon, required String text}) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 14,
            color: Colors.grey,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}