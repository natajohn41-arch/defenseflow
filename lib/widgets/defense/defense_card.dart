import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/defense.dart';
import '../../../models/student.dart';
import '../../../models/room.dart';
import '../../../models/jury.dart';
import '../../../theme/color_palette.dart';
import '../../../theme/text_styles.dart';
import '../../../theme/dimens.dart';
import '../../../utils/date_formatters.dart';
import 'jury_chip_widget.dart';
import '../../../enums/defense_status.dart';

class DefenseCard extends StatelessWidget {
  final Defense defense;
  final Student? student;
  final Room? room;
  final List<Jury>? juries;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;
  final VoidCallback? onCancel;
  final bool showDetails;
  final bool showActions;
  final bool compact;
  final bool selected;
  final bool showSelectionIndicator;
  final EdgeInsetsGeometry? margin;
  final double? elevation;
  final BorderRadiusGeometry? borderRadius;

  const DefenseCard({
    super.key,
    required this.defense,
    this.student,
    this.room,
    this.juries,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onStart,
    this.onComplete,
    this.onCancel,
    this.showDetails = true,
    this.showActions = false,
    this.compact = false,
    this.selected = false,
    this.showSelectionIndicator = false,
    this.margin,
    this.elevation,
    this.borderRadius,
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
      elevation: elevation ?? Dimens.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(Dimens.cardRadius),
        side: selected
            ? BorderSide(color: theme.primaryColor, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius ?? BorderRadius.circular(Dimens.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(Dimens.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec statut et date
              _buildHeader(context),
              const SizedBox(height: Dimens.spacingMedium),

              // Titre et informations principales
              _buildMainInfo(context),

              // Détails supplémentaires
              if (showDetails) ...[
                const SizedBox(height: Dimens.spacingMedium),
                _buildDetails(context),
              ],

              // Jury
              if (juries != null && juries!.isNotEmpty) ...[
                const SizedBox(height: Dimens.spacingMedium),
                _buildJurySection(context),
              ],

              // Actions
              if (showActions) ...[
                const SizedBox(height: Dimens.spacingMedium),
                _buildActionButtons(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactCard(BuildContext context) {
    return Card(
      margin: margin ?? const EdgeInsets.only(bottom: 8),
      elevation: elevation ?? Dimens.cardElevation / 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.cardRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Dimens.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Indicateur de statut
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: _getStatusColor(defense.status),
                  shape: BoxShape.circle,
                ),
              ),

              // Informations principales
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      defense.thesisTitle ?? 'Titre non défini',
                      style: TextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.schedule, size: 12),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            DateFormatters.formatDateTime(defense.scheduledDate),
                            style: TextStyles.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Indicateur de sélection
              if (showSelectionIndicator)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    selected ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: selected ? Colors.green : Colors.grey,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Badge de statut
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: _getStatusColor(defense.status),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            _getStatusText(defense.status),
            style: TextStyles.caption.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Date et heure
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 16),
            const SizedBox(width: 4),
            Text(
              DateFormatters.formatDate(defense.scheduledDate),
              style: TextStyles.caption,
            ),
            const SizedBox(width: 8),
            const Icon(Icons.access_time, size: 16),
            const SizedBox(width: 4),
            Text(
              DateFormat('HH:mm').format(defense.scheduledDate),
              style: TextStyles.caption,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMainInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titre du mémoire
        Text(
          defense.thesisTitle ?? 'Titre du mémoire non spécifié',
          style: TextStyles.subtitle1.copyWith(
            fontWeight: FontWeight.bold,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),

        // Étudiant
        if (student != null)
          Row(
            children: [
              const Icon(Icons.person, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${student!.firstName} ${student!.lastName}',
                  style: TextStyles.body2,
                ),
              ),
              if (student!.program != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    student!.program!,
                    style: TextStyles.caption.copyWith(color: Colors.blue),
                  ),
                ),
            ],
          ),

        // Salle
        if (room != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.room, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${room!.name} - ${room!.building}',
                  style: TextStyles.body2,
                ),
              ),
              if (room!.capacity != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${room!.capacity} places',
                    style: TextStyles.caption.copyWith(color: Colors.green),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDetails(BuildContext context) {
    final details = <Widget>[];

    // Durée
    if (defense.duration != null) {
      details.add(
        _buildDetailItem(
          icon: Icons.timer,
          label: 'Durée',
          value: '${defense.duration} min',
        ),
      );
    }

    // Type de soutenance
    if (defense.defenseType != null) {
      details.add(
        _buildDetailItem(
          icon: Icons.category,
          label: 'Type',
          value: defense.defenseType!,
        ),
      );
    }

    // Président du jury
    if (defense.juryPresidentId != null && juries != null) {
      final president = juries!.firstWhere(
        (jury) => jury.id == defense.juryPresidentId,
        orElse: () => Jury(id: '', firstName: '', lastName: '', email: ''),
      );
      if (president.id.isNotEmpty) {
        details.add(
          _buildDetailItem(
            icon: Icons.chair,
            label: 'Président',
            value: '${president.firstName} ${president.lastName}',
          ),
        );
      }
    }

    // Note finale
    if (defense.finalGrade != null) {
      details.add(
        _buildDetailItem(
          icon: Icons.grade,
          label: 'Note finale',
          value: '${defense.finalGrade!.toStringAsFixed(2)}/20',
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: details,
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyles.caption,
                ),
                Text(
                  value,
                  style: TextStyles.body2.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJurySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Membres du jury',
          style: TextStyles.subtitle2.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: juries!
              .map((jury) => JuryChipWidget(
                    jury: jury,
                    isPresident: jury.id == defense.juryPresidentId,
                    onTap: onTap,
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final actions = <Widget>[];

    // Bouton Démarrer/Continuer
    if (defense.status == DefenseStatus.scheduled ||
        defense.status == DefenseStatus.inProgress) {
      actions.add(
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onStart,
            icon: Icon(
              defense.status == DefenseStatus.scheduled
                  ? Icons.play_arrow
                  : Icons.continue_outlined,
              size: 18,
            ),
            label: Text(
              defense.status == DefenseStatus.scheduled
                  ? 'Démarrer'
                  : 'Continuer',
            ),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(40),
            ),
          ),
        ),
      );
    }

    // Bouton Terminer
    if (defense.status == DefenseStatus.inProgress) {
      actions.add(
        const SizedBox(width: 8),
      );
      actions.add(
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onComplete,
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Terminer'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(40),
            ),
          ),
        ),
      );
    }

    // Menu d'actions
    if (actions.isNotEmpty) {
      actions.add(
        const SizedBox(width: 8),
      );
    }

    actions.add(
      PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert),
        onSelected: (value) => _handleMenuAction(context, value),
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
          if (defense.status == DefenseStatus.scheduled)
            const PopupMenuItem(
              value: 'delay',
              child: Row(
                children: [
                  Icon(Icons.schedule, size: 18),
                  SizedBox(width: 8),
                  Text('Reporter'),
                ],
              ),
            ),
          if (onCancel != null && defense.status != DefenseStatus.cancelled)
            const PopupMenuItem(
              value: 'cancel',
              child: Row(
                children: [
                  Icon(Icons.cancel, size: 18, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Annuler', style: TextStyle(color: Colors.red)),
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
    );

    return Row(children: actions);
  }

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'edit':
        onEdit?.call();
        break;
      case 'delay':
        _showDelayDialog(context);
        break;
      case 'cancel':
        _showCancelConfirmation(context);
        break;
      case 'delete':
        _showDeleteConfirmation(context);
        break;
    }
  }

  void _showCancelConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler la soutenance'),
        content: const Text(
          'Êtes-vous sûr de vouloir annuler cette soutenance ? '
          'Cette action enverra une notification à tous les participants.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              onCancel?.call();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la soutenance'),
        content: const Text(
          'Cette action est irréversible. '
          'Voulez-vous vraiment supprimer cette soutenance ?',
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

  void _showDelayDialog(BuildContext context) {
    // Implémenter le dialogue de report
  }

  Color _getStatusColor(DefenseStatus status) {
    switch (status) {
      case DefenseStatus.scheduled:
        return Colors.blue;
      case DefenseStatus.inProgress:
        return Colors.orange;
      case DefenseStatus.completed:
        return Colors.green;
      case DefenseStatus.cancelled:
        return Colors.red;
      case DefenseStatus.delayed:
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(DefenseStatus status) {
    switch (status) {
      case DefenseStatus.scheduled:
        return 'Planifiée';
      case DefenseStatus.inProgress:
        return 'En cours';
      case DefenseStatus.completed:
        return 'Terminée';
      case DefenseStatus.cancelled:
        return 'Annulée';
      case DefenseStatus.delayed:
        return 'Reportée';
      default:
        return 'Inconnu';
    }
  }
}