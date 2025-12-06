import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/defense.dart';
import '../../models/student.dart';
import '../../models/room.dart';
import '../../models/jury.dart';
import '../../models/evaluation.dart';
import '../../providers/defense_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/room_provider.dart';
import '../../providers/evaluation_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/custom_card.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/defense/jury_chip_widget.dart';
import '../../utils/date_formatters.dart';
import '../../constants/route_names.dart';

class DefenseDetailScreen extends StatefulWidget {
  final String defenseId;

  const DefenseDetailScreen({
    Key? key,
    required this.defenseId,
  }) : super(key: key);

  @override
  State<DefenseDetailScreen> createState() => _DefenseDetailScreenState();
}

class _DefenseDetailScreenState extends State<DefenseDetailScreen> {
  Defense? _defense;
  Student? _student;
  Room? _room;
  List<Evaluation> _evaluations = [];
  List<Jury> _juryMembers = [];
  bool _isLoading = true;
  bool _showMoreDetails = false;

  @override
  void initState() {
    super.initState();
    _loadDefenseData();
  }

  Future<void> _loadDefenseData() async {
    setState(() => _isLoading = true);

    try {
      final defenseProvider = context.read<DefenseProvider>();
      final studentProvider = context.read<StudentProvider>();
      final roomProvider = context.read<RoomProvider>();
      final evaluationProvider = context.read<EvaluationProvider>();

      // Charger la soutenance
      _defense = defenseProvider.getDefenseById(widget.defenseId);

      if (_defense != null) {
        // Charger les données associées
        if (_defense!.studentId != null) {
          _student = studentProvider.getStudentById(_defense!.studentId!);
        }

        if (_defense!.roomId != null) {
          _room = roomProvider.getRoomById(_defense!.roomId!);
        }

        // Charger les évaluations
        await evaluationProvider.loadEvaluations(
          defenseId: widget.defenseId,
          refresh: true,
        );
        _evaluations = evaluationProvider.getEvaluationsByDefense(widget.defenseId);

        // Charger les membres du jury (pourrait être dans un JuryProvider)
        // Pour l'instant, simulons des données
        _loadJuryMembers();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erreur chargement détails soutenance: $e');
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _loadJuryMembers() {
    // Simulation de données de jury
    // Dans une application réelle, cela viendrait d'un JuryProvider
    _juryMembers = [
      Jury(
        id: '1',
        defenseId: widget.defenseId,
        professorId: 'PROF001',
        role: JuryRole.president,
        professorName: 'Prof. Jean Dupont',
        professorTitle: 'Professeur',
        professorDepartment: 'Informatique',
      ),
      Jury(
        id: '2',
        defenseId: widget.defenseId,
        professorId: 'PROF002',
        role: JuryRole.supervisor,
        professorName: 'Prof. Marie Martin',
        professorTitle: 'Maître de Conférences',
        professorDepartment: 'Mathématiques',
      ),
      Jury(
        id: '3',
        defenseId: widget.defenseId,
        professorId: 'PROF003',
        role: JuryRole.examiner,
        professorName: 'Prof. Pierre Leroy',
        professorTitle: 'Professeur',
        professorDepartment: 'Physique',
      ),
    ];
  }

  Future<void> _refreshData() async {
    await _loadDefenseData();
  }

  void _editDefense() {
    Navigator.pushNamed(
      context,
      RouteNames.editDefense,
      arguments: widget.defenseId,
    );
  }

  void _manageJury() {
    Navigator.pushNamed(
      context,
      RouteNames.juryAssignment,
      arguments: widget.defenseId,
    );
  }

  void _viewEvaluations() {
    // Naviguer vers l'écran des évaluations
  }

  void _exportDefenseInfo() {
    // Implémenter l'export PDF/Excel
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Export démarré...'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _shareDefenseInfo() {
    // Partager les informations
  }

  void _changeStatus(DefenseStatus newStatus) {
    if (_defense == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Changer le statut'),
        content: Text(
          'Changer le statut de "${_defense!.thesisTitle}" à "${newStatus.displayName}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _updateDefenseStatus(newStatus);
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateDefenseStatus(DefenseStatus newStatus) async {
    if (_defense == null) return;

    setState(() => _isLoading = true);

    try {
      final defenseProvider = context.read<DefenseProvider>();
      final updatedDefense = _defense!.copyWith(status: newStatus);
      await defenseProvider.updateDefense(updatedDefense);
      
      setState(() => _defense = updatedDefense);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Statut changé à ${newStatus.displayName}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Détails de la soutenance',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Actualiser',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editDefense,
            tooltip: 'Modifier',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _defense == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 60,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Soutenance non trouvée',
                        style: TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Retour'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _refreshData,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // En-tête avec statut
                        _buildHeaderSection(),
                        const SizedBox(height: 24),

                        // Informations générales
                        _buildGeneralInfoSection(),
                        const SizedBox(height: 24),

                        // Jury
                        _buildJurySection(),
                        const SizedBox(height: 24),

                        // Évaluations
                        if (_evaluations.isNotEmpty) ...[
                          _buildEvaluationsSection(),
                          const SizedBox(height: 24),
                        ],

                        // Détails supplémentaires
                        _buildAdditionalDetailsSection(),
                        const SizedBox(height: 32),

                        // Actions
                        _buildActionsSection(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildHeaderSection() {
    return CustomCard(
      color: _defense!.status.color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              _defense!.status.icon,
              color: _defense!.status.color,
              size: 36,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _defense!.status.displayName,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _defense!.status.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormatters.formatDateTimeWithWeekday(_defense!.scheduledDate),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  if (_defense!.isPast)
                    Text(
                      'Terminée il y a ${_defense!.scheduledDate.difference(DateTime.now()).abs().inDays} jours',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuButton<DefenseStatus>(
              onSelected: _changeStatus,
              itemBuilder: (context) => DefenseStatus.values.map((status) {
                return PopupMenuItem<DefenseStatus>(
                  value: status,
                  child: Row(
                    children: [
                      Icon(status.icon, color: status.color, size: 20),
                      const SizedBox(width: 8),
                      Text(status.displayName),
                    ],
                  ),
                );
              }).toList(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.more_vert),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeneralInfoSection() {
    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informations générales',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            _buildInfoRow(
              icon: Icons.title,
              label: 'Titre du mémoire',
              value: _defense!.thesisTitle,
              isImportant: true,
            ),
            _buildInfoRow(
              icon: Icons.person,
              label: 'Étudiant',
              value: _student?.fullName ?? _defense!.studentId ?? 'Non spécifié',
              subValue: _student?.program ?? _student?.levelDisplay,
            ),
            _buildInfoRow(
              icon: Icons.meeting_room,
              label: 'Salle',
              value: _room?.fullName ?? _defense!.roomId ?? 'Non spécifiée',
              subValue: _room?.capacityText,
            ),
            _buildInfoRow(
              icon: Icons.access_time,
              label: 'Horaire',
              value: '${_defense!.formattedTime} - ${_defense!.endTime.formattedTime}',
              subValue: '${_defense!.duration} minutes',
            ),
            _buildInfoRow(
              icon: Icons.school,
              label: 'Type',
              value: _defense!.defenseType,
            ),
            if (_defense!.finalGrade != null)
              _buildInfoRow(
                icon: Icons.grade,
                label: 'Note finale',
                value: _defense!.finalGrade!.toStringAsFixed(2),
                subValue: '/20',
                isImportant: true,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildJurySection() {
    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Composition du jury',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: _manageJury,
                  icon: const Icon(Icons.group_add),
                  label: const Text('Gérer'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_juryMembers.isEmpty)
              const Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 60,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Aucun membre du jury assigné',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _juryMembers.map((jury) {
                  return JuryChipWidget(
                    professorName: jury.professorName ?? 'Professeur',
                    role: jury.role,
                    department: jury.professorDepartment,
                    title: jury.professorTitle,
                    onTap: () {
                      // Voir le profil du professeur
                    },
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEvaluationsSection() {
    final averageGrade = _evaluations
            .where((e) => e.grade != null)
            .map((e) => e.grade!)
            .fold(0.0, (sum, grade) => sum + grade) /
        _evaluations.where((e) => e.grade != null).length;

    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Évaluations',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    Chip(
                      label: Text('${_evaluations.length} éval.'),
                      backgroundColor: Colors.blue.shade50,
                    ),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text('Moy: ${averageGrade.toStringAsFixed(2)}'),
                      backgroundColor: Colors.green.shade50,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _evaluations.take(3).length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final evaluation = _evaluations[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: evaluation.grade != null
                        ? Colors.green.shade50
                        : Colors.grey.shade50,
                    child: Icon(
                      evaluation.grade != null
                          ? Icons.grade
                          : Icons.hourglass_empty,
                      color: evaluation.grade != null
                          ? Colors.green
                          : Colors.grey,
                    ),
                  ),
                  title: Text(
                    evaluation.professorName ?? 'Évaluateur ${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    evaluation.gradeDisplay,
                    style: TextStyle(
                      color: evaluation.grade != null
                          ? Colors.green
                          : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: evaluation.comments != null
                      ? const Icon(Icons.comment, color: Colors.blue)
                      : null,
                  onTap: _viewEvaluations,
                );
              },
            ),

            if (_evaluations.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Center(
                  child: TextButton(
                    onPressed: _viewEvaluations,
                    child: Text(
                      'Voir les ${_evaluations.length - 3} autres évaluations',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExpansionTile(
          title: const Text('Détails supplémentaires'),
          leading: const Icon(Icons.info_outline),
          initiallyExpanded: _showMoreDetails,
          onExpansionChanged: (expanded) {
            setState(() => _showMoreDetails = expanded);
          },
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  if (_defense!.remarks != null)
                    _buildInfoRow(
                      icon: Icons.notes,
                      label: 'Remarques',
                      value: _defense!.remarks!,
                    ),
                  _buildInfoRow(
                    icon: Icons.calendar_today,
                    label: 'Date de création',
                    value: DateFormatters.formatDateTimeWithWeekday(
                        _defense!.createdAt ?? DateTime.now()),
                  ),
                  if (_defense!.updatedAt != null)
                    _buildInfoRow(
                      icon: Icons.update,
                      label: 'Dernière modification',
                      value: DateFormatters.formatDateTimeWithWeekday(
                          _defense!.updatedAt!),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionsSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'Exporter',
                icon: Icons.download,
                onPressed: _exportDefenseInfo,
                variant: ButtonVariant.outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomButton(
                text: 'Partager',
                icon: Icons.share,
                onPressed: _shareDefenseInfo,
                variant: ButtonVariant.outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CustomButton(
          text: 'Gérer le jury',
          icon: Icons.people,
          onPressed: _manageJury,
          isFullWidth: true,
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    String? subValue,
    bool isImportant = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        value,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              isImportant ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (subValue != null)
                      Text(
                        subValue,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}