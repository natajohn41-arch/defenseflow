import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/defense.dart';
import '../../models/jury.dart';
import '../../models/professor.dart';
import '../../providers/defense_provider.dart';
import '../../providers/professor_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/custom_card.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/defense/jury_chip_widget.dart';
import '../../utils/date_formatters.dart';
import '../../constants/route_names.dart';

class JuryAssignmentScreen extends StatefulWidget {
  final String defenseId;

  const JuryAssignmentScreen({
    Key? key,
    required this.defenseId,
  }) : super(key: key);

  @override
  State<JuryAssignmentScreen> createState() => _JuryAssignmentScreenState();
}

class _JuryAssignmentScreenState extends State<JuryAssignmentScreen> {
  late Defense? _defense;
  List<Jury> _juryMembers = [];
  List<Professor> _availableProfessors = [];
  JuryRole _selectedRole = JuryRole.examiner;
  bool _isLoading = false;
  bool _isSaving = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final defenseProvider = context.read<DefenseProvider>();
      final professorProvider = context.read<ProfessorProvider>();

      // Charger la soutenance
      _defense = defenseProvider.getDefenseById(widget.defenseId);

      // Charger les professeurs disponibles
      await professorProvider.loadProfessors(refresh: true);
      _availableProfessors = professorProvider.professors;

      // Charger les membres du jury existants
      _loadExistingJury();

      // Filtrer les professeurs déjà dans le jury
      _filterAvailableProfessors();
    } catch (e) {
      if (kDebugMode) {
        print('JuryAssignmentScreen loadData error: $e');
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _loadExistingJury() {
    // Simulation de données existantes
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
    ];
  }

  void _filterAvailableProfessors() {
    // Filtrer les professeurs qui ne sont pas déjà dans le jury
    final juryProfessorIds = _juryMembers.map((j) => j.professorId).toSet();
    _availableProfessors = _availableProfessors
        .where((professor) => !juryProfessorIds.contains(professor.id))
        .toList();
  }

  void _addProfessorToJury(Professor professor) {
    final newJuryMember = Jury(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      defenseId: widget.defenseId,
      professorId: professor.id,
      role: _selectedRole,
      professorName: professor.fullName,
      professorTitle: professor.title?.displayName,
      professorDepartment: professor.department,
      orderIndex: _juryMembers.length,
    );

    setState(() {
      _juryMembers.add(newJuryMember);
      // Retirer le professeur de la liste des disponibles
      _availableProfessors.removeWhere((p) => p.id == professor.id);
    });
  }

  void _removeFromJury(int index) {
    final removedJury = _juryMembers[index];
    final professor = Professor(
      id: removedJury.professorId,
      userId: removedJury.professorId,
      department: removedJury.professorDepartment ?? '',
      firstName: removedJury.professorName?.split(' ').first ?? 'Prénom',
      lastName: removedJury.professorName?.split(' ').last ?? 'Nom',
      title: _parseProfessorTitle(removedJury.professorTitle),
    );

    setState(() {
      _juryMembers.removeAt(index);
      _availableProfessors.add(professor);
    });
  }

  ProfessorTitle? _parseProfessorTitle(String? title) {
    if (title == null) return null;
    switch (title) {
      case 'Professeur':
        return ProfessorTitle.professor;
      case 'Maître de Conférences':
        return ProfessorTitle.associateProfessor;
      default:
        return null;
    }
  }

  void _changeRole(int index, JuryRole newRole) {
    setState(() {
      _juryMembers[index] = _juryMembers[index].copyWith(role: newRole);
    });
  }

  void _setAsPresident(int index) {
    // Retirer le rôle de président de tous les autres membres
    for (int i = 0; i < _juryMembers.length; i++) {
      if (_juryMembers[i].role == JuryRole.president) {
        _juryMembers[i] = _juryMembers[i].copyWith(role: JuryRole.examiner);
      }
    }

    // Définir le nouveau président
    _juryMembers[index] = _juryMembers[index].copyWith(role: JuryRole.president);
    setState(() {});
  }

  Future<void> _saveJury() async {
    if (_juryMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez ajouter au moins un membre au jury'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Vérifier qu'il y a un président
    final hasPresident = _juryMembers.any((j) => j.isPresident);
    if (!hasPresident) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez désigner un président du jury'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Vérifier qu'il y a un encadrant (s'il s'agit d'un encadrant de thèse)
    final hasSupervisor = _juryMembers.any((j) => j.isSupervisor);
    if (!hasSupervisor && _defense?.defenseType == 'Master') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Un encadrant est requis pour une soutenance de Master'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Ici, vous enverriez les données au serveur
      // Pour l'instant, on simule un délai
      await Future.delayed(const Duration(seconds: 1));

      // Mettre à jour la soutenance avec le jury
      if (_defense != null) {
        final updatedDefense = _defense!.copyWith(
          juryIds: _juryMembers.map((j) => j.professorId).toList(),
          juryPresidentId: _juryMembers
              .firstWhere((j) => j.isPresident)
              .professorId,
        );

        final defenseProvider = context.read<DefenseProvider>();
        await defenseProvider.updateDefense(updatedDefense);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jury enregistré avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        
        await Future.delayed(const Duration(milliseconds: 1500));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  List<Professor> get _filteredProfessors {
    if (_searchQuery.isEmpty) return _availableProfessors;
    
    final query = _searchQuery.toLowerCase();
    return _availableProfessors.where((professor) {
      return professor.fullName.toLowerCase().contains(query) ||
             professor.department.toLowerCase().contains(query) ||
             (professor.title?.displayName.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Composition du jury',
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isSaving ? null : _saveJury,
            tooltip: 'Enregistrer',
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
              : Column(
                  children: [
                    // En-tête de la soutenance
                    _buildDefenseHeader(),
                    
                    // Jury actuel
                    _buildCurrentJurySection(),
                    
                    // Sélection des professeurs
                    Expanded(
                      child: _buildProfessorSelectionSection(),
                    ),
                    
                    // Bouton de sauvegarde
                    _buildSaveButton(),
                  ],
                ),
    );
  }

  Widget _buildDefenseHeader() {
    return CustomCard(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _defense!.thesisTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  _defense!.studentId ?? 'Étudiant non spécifié',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  DateFormatters.formatDate(_defense!.scheduledDate),
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.school, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  _defense!.defenseType,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentJurySection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Membres du jury',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Chip(
                label: Text('${_juryMembers.length} membres'),
                backgroundColor: Colors.blue.shade50,
              ),
            ],
          ),
          const SizedBox(height: 12),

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
                  SizedBox(height: 8),
                  Text(
                    'Ajoutez des professeurs depuis la liste ci-dessous',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(_juryMembers.length, (index) {
                final jury = _juryMembers[index];
                return Stack(
                  children: [
                    JuryChipWidget(
                      professorName: jury.professorName ?? 'Professeur',
                      role: jury.role,
                      department: jury.professorDepartment,
                      title: jury.professorTitle,
                      showRemoveButton: true,
                      onRemove: () => _removeFromJury(index),
                    ),
                    
                    // Menu pour changer le rôle
                    Positioned(
                      top: 0,
                      right: 0,
                      child: PopupMenuButton<JuryRole>(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: JuryRole.supervisor,
                            child: Text('Encadrant'),
                          ),
                          const PopupMenuItem(
                            value: JuryRole.examiner,
                            child: Text('Examinateur'),
                          ),
                          const PopupMenuItem(
                            value: JuryRole.president,
                            child: Text('Président'),
                          ),
                          const PopupMenuItem(
                            value: JuryRole.reviewer,
                            child: Text('Rapporteur'),
                          ),
                        ],
                        onSelected: (value) => _changeRole(index, value),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: jury.isPresident ? Colors.red : Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            jury.isPresident ? Icons.star : Icons.edit,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    
                    // Bouton pour définir comme président
                    if (!jury.isPresident)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: IconButton(
                          icon: const Icon(Icons.star_border, size: 16),
                          color: Colors.amber,
                          onPressed: () => _setAsPresident(index),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                  ],
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _buildProfessorSelectionSection() {
    return Column(
      children: [
        // Barre de recherche
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Rechercher un professeur...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),

        // Sélecteur de rôle
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Text(
                'Rôle à assigner: ',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 8),
              DropdownButton<JuryRole>(
                value: _selectedRole,
                items: [
                  DropdownMenuItem(
                    value: JuryRole.supervisor,
                    child: Text(JuryRole.supervisor.displayName),
                  ),
                  DropdownMenuItem(
                    value: JuryRole.examiner,
                    child: Text(JuryRole.examiner.displayName),
                  ),
                  DropdownMenuItem(
                    value: JuryRole.president,
                    child: Text(JuryRole.president.displayName),
                  ),
                  DropdownMenuItem(
                    value: JuryRole.reviewer,
                    child: Text(JuryRole.reviewer.displayName),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedRole = value);
                  }
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Liste des professeurs
        Expanded(
          child: _filteredProfessors.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.search_off,
                        size: 60,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _searchQuery.isEmpty
                            ? 'Tous les professeurs sont dans le jury'
                            : 'Aucun professeur ne correspond à votre recherche',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filteredProfessors.length,
                  itemBuilder: (context, index) {
                    final professor = _filteredProfessors[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: CustomCard(
                        onTap: () => _addProfessorToJury(professor),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.blue.shade50,
                                child: Text(
                                  professor.initials,
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      professor.fullName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${professor.title?.displayName ?? ''} • ${professor.department}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    if (professor.expertise != null &&
                                        professor.expertise!.isNotEmpty)
                                      Text(
                                        'Expertises: ${professor.expertise!.join(', ')}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                          fontStyle: FontStyle.italic,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                color: Colors.blue,
                                onPressed: () => _addProfessorToJury(professor),
                                tooltip: 'Ajouter au jury',
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: CustomButton(
          text: _isSaving ? 'Enregistrement...' : 'Enregistrer le jury',
          onPressed: _isSaving ? null : _saveJury,
          isLoading: _isSaving,
          isFullWidth: true,
          icon: Icons.save,
        ),
      ),
    );
  }
}