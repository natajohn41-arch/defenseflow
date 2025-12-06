import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/defense_provider.dart';
import '../../providers/thesis_provider.dart';
import '../../constants/route_names.dart';
import '../../widgets/common/custom_card.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({Key? key}) : super(key: key);

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  bool _isLoading = false;
  int _selectedTab = 0; // 0: Aperçu, 1: Mémoire, 2: Soutenance

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    try {
      final studentProvider = context.read<StudentProvider>();
      final defenseProvider = context.read<DefenseProvider>();
      final thesisProvider = context.read<ThesisProvider>();

      await Future.wait([
        studentProvider.loadStudents(refresh: true),
        defenseProvider.loadTodayDefenses(),
        defenseProvider.loadUpcomingDefenses(),
        thesisProvider.loadTheses(refresh: true),
      ]);
    } catch (e) {
      if (kDebugMode) {
        print('StudentDashboard loadInitialData error: $e');
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleRefresh() async {
    await _loadInitialData();
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, RouteNames.login);
            },
            child: const Text(
              'Déconnexion',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final student = context.watch<StudentProvider>().getStudentById(user?.id ?? '');
    final thesisProvider = context.watch<ThesisProvider>();
    final defenseProvider = context.watch<DefenseProvider>();

    final myThesis = student != null && student.thesisId != null
        ? thesisProvider.getThesisById(student.thesisId!)
        : null;

    final myDefenses = defenseProvider.getDefensesByStudent(user?.id ?? '');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord Étudiant'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _handleRefresh,
            tooltip: 'Actualiser',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Déconnexion',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  Material(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    child: TabBar(
                      indicatorColor: Theme.of(context).primaryColor,
                      labelColor: Theme.of(context).primaryColor,
                      unselectedLabelColor: Colors.grey,
                      tabs: const [
                        Tab(
                          icon: Icon(Icons.dashboard),
                          text: 'Aperçu',
                        ),
                        Tab(
                          icon: Icon(Icons.description),
                          text: 'Mon mémoire',
                        ),
                        Tab(
                          icon: Icon(Icons.school),
                          text: 'Ma soutenance',
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        // Onglet 1: Aperçu
                        _buildOverviewTab(user, student, myThesis, myDefenses),

                        // Onglet 2: Mon mémoire
                        _buildThesisTab(myThesis),

                        // Onglet 3: Ma soutenance
                        _buildDefenseTab(myDefenses),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildOverviewTab(
    User? user,
    Student? student,
    Thesis? thesis,
    List<Defense> defenses,
  ) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec informations personnelles
            _buildStudentHeader(user, student),
            const SizedBox(height: 32),

            // Statistiques rapides
            _buildQuickStats(thesis, defenses),
            const SizedBox(height: 32),

            // Mémoire
            _buildThesisCard(thesis),
            const SizedBox(height: 20),

            // Soutenance
            _buildDefenseCard(defenses),
            const SizedBox(height: 20),

            // Actions rapides
            _buildQuickActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentHeader(User? user, Student? student) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bonjour, ${user?.firstName} ${user?.lastName}',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          student?.program ?? 'Programme non spécifié',
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Niveau: ${student?.levelDisplay} • Promotion: ${student?.promotionYear ?? 'N/A'}',
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          'Numéro étudiant: ${student?.studentNumber ?? 'Non attribué'}',
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 8),
        const Divider(),
      ],
    );
  }

  Widget _buildQuickStats(Thesis? thesis, List<Defense> defenses) {
    final upcomingDefense = defenses.firstWhere(
      (d) => !d.isPast,
      orElse: () => Defense(
        id: '',
        thesisTitle: '',
        scheduledDate: DateTime.now(),
        status: DefenseStatus.scheduled,
      ),
    );

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _StatCard(
          title: 'Moyenne',
          value: student?.averageGradeDisplay ?? '--/20',
          subtitle: student?.isEligibleForDefense == true
              ? 'Éligible'
              : 'Non éligible',
          icon: Icons.grade,
          color: student?.isEligibleForDefense == true ? Colors.green : Colors.orange,
        ),
        _StatCard(
          title: 'Statut mémoire',
          value: thesis?.status.displayName ?? 'Non commencé',
          subtitle: thesis?.submissionDate != null
              ? 'Soumis le ${thesis?.formattedDate}'
              : 'Non soumis',
          icon: Icons.description,
          color: thesis?.status.color ?? Colors.grey,
        ),
        _StatCard(
          title: 'Soutenance',
          value: upcomingDefense.id.isNotEmpty ? 'Programmée' : 'Non programmée',
          subtitle: upcomingDefense.id.isNotEmpty
              ? upcomingDefense.formattedDate
              : 'À planifier',
          icon: Icons.school,
          color: upcomingDefense.id.isNotEmpty ? Colors.blue : Colors.grey,
        ),
        _StatCard(
          title: 'Encadrant',
          value: student?.hasSupervisor == true ? 'Assigné' : 'À assigner',
          subtitle: student?.hasSupervisor == true
              ? 'À contacter'
              : 'En attente',
          icon: Icons.supervised_user_circle,
          color: student?.hasSupervisor == true ? Colors.purple : Colors.grey,
        ),
      ],
    );
  }

  Widget _buildThesisCard(Thesis? thesis) {
    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.description, color: Colors.blue),
                SizedBox(width: 12),
                Text(
                  'Mon mémoire',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (thesis == null)
              const Column(
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Aucun mémoire enregistré',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Commencez par créer votre mémoire',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              )
            else ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: thesis.status.color.withOpacity(0.2),
                  child: Icon(thesis.status.icon, color: thesis.status.color),
                ),
                title: Text(
                  thesis.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      thesis.status.displayName,
                      style: TextStyle(
                        color: thesis.status.color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (thesis.submissionDate != null)
                      Text(
                        'Soumis le: ${thesis.formattedDate}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.type_specimen, size: 16),
                    label: Text(thesis.typeDisplay),
                  ),
                  if (thesis.grade != null)
                    Chip(
                      avatar: const Icon(Icons.grade, size: 16),
                      label: Text('${thesis.grade!.toStringAsFixed(1)}/20'),
                      backgroundColor: Colors.green.shade50,
                    ),
                  if (thesis.fileName != null)
                    Chip(
                      avatar: const Icon(Icons.insert_drive_file, size: 16),
                      label: Text(thesis.fileSizeDisplay),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      RouteNames.thesisDetail,
                      arguments: thesis.id,
                    );
                  },
                  child: const Text('Gérer mon mémoire'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDefenseCard(List<Defense> defenses) {
    final upcomingDefenses = defenses.where((d) => !d.isPast).toList();
    final nextDefense = upcomingDefenses.isNotEmpty ? upcomingDefenses.first : null;

    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.school, color: Colors.green),
                SizedBox(width: 12),
                Text(
                  'Ma soutenance',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (nextDefense == null)
              const Column(
                children: [
                  Icon(
                    Icons.schedule_send_outlined,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Aucune soutenance programmée',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Votre soutenance sera planifiée ultérieurement',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              )
            else ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: nextDefense.status.color.withOpacity(0.2),
                  child: Icon(
                    nextDefense.isToday
                        ? Icons.today
                        : Icons.calendar_today,
                    color: nextDefense.status.color,
                  ),
                ),
                title: Text(
                  nextDefense.thesisTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      '${nextDefense.formattedDate} ${nextDefense.formattedTime}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      'Durée: ${nextDefense.duration} min • ${nextDefense.statusText}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (nextDefense.roomId != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.meeting_room, size: 20),
                  title: const Text('Salle'),
                  subtitle: Text(
                    nextDefense.roomId!,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              if (nextDefense.juryIds?.isNotEmpty == true)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.people, size: 20),
                  title: const Text('Jury'),
                  subtitle: Text(
                    '${nextDefense.juryIds?.length ?? 0} membres',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      RouteNames.defenseDetail,
                      arguments: nextDefense.id,
                    );
                  },
                  child: const Text('Détails de la soutenance'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Actions rapides',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ActionChip(
              avatar: const Icon(Icons.upload, size: 18),
              label: const Text('Déposer mémoire'),
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.thesisUpload);
              },
            ),
            ActionChip(
              avatar: const Icon(Icons.download, size: 18),
              label: const Text('Mes documents'),
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.documents);
              },
            ),
            ActionChip(
              avatar: const Icon(Icons.calendar_today, size: 18),
              label: const Text('Calendrier'),
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.calendar);
              },
            ),
            ActionChip(
              avatar: const Icon(Icons.message, size: 18),
              label: const Text('Messages'),
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.messages);
              },
            ),
            ActionChip(
              avatar: const Icon(Icons.person, size: 18),
              label: const Text('Mon profil'),
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.profile);
              },
            ),
            ActionChip(
              avatar: const Icon(Icons.help, size: 18),
              label: const Text('Aide'),
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.help);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildThesisTab(Thesis? thesis) {
    return thesis == null
        ? _buildEmptyThesisState()
        : _buildThesisDetail(thesis);
  }

  Widget _buildEmptyThesisState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.description_outlined,
              size: 100,
              color: Colors.grey,
            ),
            const SizedBox(height: 24),
            const Text(
              'Vous n\'avez pas encore de mémoire',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Créez votre mémoire pour commencer votre parcours académique',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.thesisCreate);
              },
              icon: const Icon(Icons.add),
              label: const Text('Créer mon mémoire'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThesisDetail(Thesis thesis) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                thesis.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Chip(
                label: Text(thesis.status.displayName),
                backgroundColor: thesis.status.color.withOpacity(0.1),
                labelStyle: TextStyle(color: thesis.status.color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (thesis.subtitle != null) Text(
            thesis.subtitle!,
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
            ),
          ),
          const Divider(height: 32),

          // Informations
          _buildThesisInfoSection(thesis),
          const SizedBox(height: 24),

          // Actions
          _buildThesisActions(thesis),
        ],
      ),
    );
  }

  Widget _buildThesisInfoSection(Thesis thesis) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Informations du mémoire',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _InfoItem(
              icon: Icons.type_specimen,
              label: 'Type',
              value: thesis.typeDisplay,
            ),
            _InfoItem(
              icon: Icons.date_range,
              label: 'Date de soumission',
              value: thesis.submissionDate?.formattedDate ?? 'Non soumis',
            ),
            _InfoItem(
              icon: Icons.description,
              label: 'Format',
              value: thesis.fileType ?? 'Non spécifié',
            ),
            _InfoItem(
              icon: Icons.storage,
              label: 'Taille',
              value: thesis.fileSizeDisplay,
            ),
            _InfoItem(
              icon: Icons.grade,
              label: 'Note',
              value: thesis.gradeDisplay,
            ),
            _InfoItem(
              icon: Icons.notes,
              label: 'Pages',
              value: thesis.pageCount?.toString() ?? 'N/A',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildThesisActions(Thesis thesis) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Actions disponibles',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (thesis.status.canBeModified)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    RouteNames.thesisEdit,
                    arguments: thesis.id,
                  );
                },
                icon: const Icon(Icons.edit),
                label: const Text('Modifier'),
              ),
            if (thesis.hasFile)
              OutlinedButton.icon(
                onPressed: () {
                  // Télécharger le fichier
                },
                icon: const Icon(Icons.download),
                label: const Text('Télécharger'),
              ),
            if (thesis.status == ThesisStatus.correctionsRequested)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, RouteNames.thesisCorrections);
                },
                icon: const Icon(Icons.feedback),
                label: const Text('Appliquer corrections'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDefenseTab(List<Defense> defenses) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mes soutenances',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Historique et planning de vos soutenances',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 24),

            if (defenses.isEmpty)
              _buildEmptyDefensesState()
            else
              _buildDefensesList(defenses),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyDefensesState() {
    return Center(
      child: Column(
        children: [
          const Icon(
            Icons.schedule_send_outlined,
            size: 100,
            color: Colors.grey,
          ),
          const SizedBox(height: 24),
          const Text(
            'Aucune soutenance programmée',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Votre soutenance sera planifiée par votre encadrant',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, RouteNames.calendar);
            },
            child: const Text('Voir le calendrier'),
          ),
        ],
      ),
    );
  }

  Widget _buildDefensesList(List<Defense> defenses) {
    final upcomingDefenses = defenses.where((d) => !d.isPast).toList();
    final pastDefenses = defenses.where((d) => d.isPast).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (upcomingDefenses.isNotEmpty) ...[
          const Text(
            'À venir',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...upcomingDefenses.map((defense) {
            return _DefenseCard(
              defense: defense,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  RouteNames.defenseDetail,
                  arguments: defense.id,
                );
              },
            );
          }),
          const SizedBox(height: 24),
        ],

        if (pastDefenses.isNotEmpty) ...[
          const Text(
            'Passées',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...pastDefenses.map((defense) {
            return _DefenseCard(
              defense: defense,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  RouteNames.defenseDetail,
                  arguments: defense.id,
                );
              },
            );
          }),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 24, color: color),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _DefenseCard extends StatelessWidget {
  final Defense defense;
  final VoidCallback onTap;

  const _DefenseCard({
    required this.defense,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    defense.thesisTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Chip(
                  label: Text(defense.statusText),
                  backgroundColor: defense.status.color.withOpacity(0.1),
                  labelStyle: TextStyle(color: defense.status.color),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  '${defense.formattedDate} ${defense.formattedTime}',
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.schedule, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${defense.duration} min',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (defense.roomId != null)
              Row(
                children: [
                  const Icon(Icons.meeting_room, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    defense.roomId!,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            if (defense.isPast && defense.finalGrade != null)
              Row(
                children: [
                  const Icon(Icons.grade, size: 16, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    'Note: ${defense.finalGrade!.toStringAsFixed(2)}/20',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}