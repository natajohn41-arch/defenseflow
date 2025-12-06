import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/defense_provider.dart';
import '../../providers/evaluation_provider.dart';
import '../../constants/route_names.dart';
import '../../widgets/common/custom_card.dart';

class ProfessorDashboard extends StatefulWidget {
  const ProfessorDashboard({Key? key}) : super(key: key);

  @override
  State<ProfessorDashboard> createState() => _ProfessorDashboardState();
}

class _ProfessorDashboardState extends State<ProfessorDashboard> {
  bool _isLoading = false;
  int _selectedTab = 0; // 0: Mes étudiants, 1: Évaluations, 2: Soutenances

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

      // Charger uniquement les étudiants de ce professeur
      await Future.wait([
        studentProvider.loadStudents(refresh: true),
        defenseProvider.loadTodayDefenses(),
        defenseProvider.loadUpcomingDefenses(),
      ]);
    } catch (e) {
      if (kDebugMode) {
        print('ProfessorDashboard loadInitialData error: $e');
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
    final studentProvider = context.watch<StudentProvider>();
    final defenseProvider = context.watch<DefenseProvider>();

    // Filtrer les étudiants encadrés par ce professeur
    final supervisedStudents = studentProvider.getStudentsBySupervisor(user?.id ?? '');
    final defensesAsJury = defenseProvider.getDefensesByProfessor(user?.id ?? '');
    final todayDefenses = defenseProvider.todayDefenses.where((defense) {
      return defense.juryIds?.contains(user?.id ?? '') == true ||
             defense.juryPresidentId == user?.id;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord Enseignant'),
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
                          icon: Icon(Icons.supervised_user_circle),
                          text: 'Mes étudiants',
                        ),
                        Tab(
                          icon: Icon(Icons.grade),
                          text: 'Évaluations',
                        ),
                        Tab(
                          icon: Icon(Icons.schedule),
                          text: 'Soutenances',
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        // Onglet 1: Mes étudiants
                        _buildStudentsTab(supervisedStudents),

                        // Onglet 2: Évaluations
                        _buildEvaluationsTab(),

                        // Onglet 3: Soutenances
                        _buildDefensesTab(defensesAsJury, todayDefenses),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStudentsTab(List<Student> supervisedStudents) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec statistiques
            _buildStatsHeader(supervisedStudents),
            const SizedBox(height: 32),

            // Liste des étudiants
            _buildStudentsList(supervisedStudents),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsHeader(List<Student> students) {
    final studentsWithThesis = students.where((s) => s.hasThesis).length;
    final studentsDefended = students.where((s) => s.isEligibleForDefense).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mes étudiants encadrés',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Département: ${context.watch<AuthProvider>().user?.department ?? 'Non spécifié'}',
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 24),

        // Statistiques
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _StatCard(
              title: 'Étudiants encadrés',
              value: students.length.toString(),
              subtitle: '${studentsWithThesis} avec mémoire',
              icon: Icons.supervised_user_circle,
              color: Colors.blue,
            ),
            _StatCard(
              title: 'Mémoires à évaluer',
              value: '3', // À calculer dynamiquement
              subtitle: 'En attente de correction',
              icon: Icons.description,
              color: Colors.orange,
            ),
            _StatCard(
              title: 'Soutenances cette semaine',
              value: '2', // À calculer dynamiquement
              subtitle: 'À venir',
              icon: Icons.schedule,
              color: Colors.green,
            ),
            _StatCard(
              title: 'Taux de réussite',
              value: '85%',
              subtitle: '${studentsDefended} éligibles',
              icon: Icons.analytics,
              color: Colors.purple,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStudentsList(List<Student> students) {
    if (students.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.supervised_user_circle_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Aucun étudiant encadré',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Vous n\'êtes actuellement encadrant d\'aucun étudiant.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Liste des étudiants',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: students.length,
          itemBuilder: (context, index) {
            final student = students[index];
            return _StudentCard(
              student: student,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  RouteNames.studentDetail,
                  arguments: student.id,
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildEvaluationsTab() {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Évaluations en attente',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mémoires à corriger et évaluer',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 24),

            // Liste des évaluations
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5, // À remplacer par données réelles
              itemBuilder: (context, index) {
                return CustomCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange.withOpacity(0.2),
                      child: const Icon(
                        Icons.description,
                        color: Colors.orange,
                      ),
                    ),
                    title: const Text(
                      'IA et apprentissage profond pour la santé',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        const Text('Étudiant: Alice Durand'),
                        const SizedBox(height: 2),
                        Text(
                          'Soumis le 15 déc. 2024',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                    trailing: const Chip(
                      label: Text('À évaluer'),
                      backgroundColor: Colors.orange,
                      labelStyle: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      // Naviguer vers l'évaluation
                      Navigator.pushNamed(context, RouteNames.evaluation);
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefensesTab(List<Defense> defensesAsJury, List<Defense> todayDefenses) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Soutenances aujourd'hui
            if (todayDefenses.isNotEmpty) ...[
              const Text(
                'Soutenances aujourd\'hui',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...todayDefenses.map((defense) {
                return CustomCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: defense.status.color.withOpacity(0.2),
                      child: Icon(
                        Icons.school,
                        color: defense.status.color,
                      ),
                    ),
                    title: Text(
                      defense.thesisTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('${defense.formattedTime} • ${defense.statusText}'),
                        const SizedBox(height: 2),
                        Text(
                          defense.defenseType,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                    trailing: Chip(
                      label: Text(
                        defense.juryPresidentId == context.read<AuthProvider>().user?.id
                            ? 'Président'
                            : 'Membre',
                      ),
                      backgroundColor: defense.juryPresidentId ==
                              context.read<AuthProvider>().user?.id
                          ? Colors.red.withOpacity(0.1)
                          : Colors.blue.withOpacity(0.1),
                      labelStyle: TextStyle(
                        color: defense.juryPresidentId