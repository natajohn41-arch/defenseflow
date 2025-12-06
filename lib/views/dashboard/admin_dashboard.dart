import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/defense_provider.dart';
import '../../providers/room_provider.dart';
import '../../constants/route_names.dart';
import '../../widgets/common/custom_card.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  bool _isLoading = false;
  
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
      final roomProvider = context.read<RoomProvider>();
      
      await Future.wait([
        studentProvider.loadStudents(refresh: true),
        defenseProvider.loadTodayDefenses(),
        defenseProvider.loadUpcomingDefenses(),
        roomProvider.loadRooms(refresh: true),
      ]);
    } catch (e) {
      if (kDebugMode) {
        print('AdminDashboard loadInitialData error: $e');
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
    final roomProvider = context.watch<RoomProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord Administrateur'),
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
          : RefreshIndicator(
              onRefresh: _handleRefresh,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête
                    _buildHeader(user),
                    const SizedBox(height: 32),

                    // Statistiques rapides
                    _buildQuickStats(studentProvider, defenseProvider, roomProvider),
                    const SizedBox(height: 32),

                    // Actions rapides
                    _buildQuickActions(),

                    // Soutenances aujourd'hui
                    _buildTodayDefenses(defenseProvider),

                    // Soutenances à venir
                    _buildUpcomingDefenses(defenseProvider),

                    // Derniers étudiants inscrits
                    _buildRecentStudents(studentProvider),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader(User? user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bienvenue, ${user?.firstName} ${user?.lastName}',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Administrateur • ${user?.email}',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 8),
        const Divider(),
      ],
    );
  }

  Widget _buildQuickStats(StudentProvider studentProvider, DefenseProvider defenseProvider, RoomProvider roomProvider) {
    final studentStats = studentProvider.getLocalStats();
    final defenseStats = defenseProvider.getStats();
    final roomStats = roomProvider.getStats();

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _StatCard(
          title: 'Étudiants',
          value: studentStats['total']?.toString() ?? '0',
          subtitle: '${studentStats['active'] ?? 0} actifs',
          icon: Icons.people_outline,
          color: Colors.blue,
          onTap: () {
            Navigator.pushNamed(context, RouteNames.studentList);
          },
        ),
        _StatCard(
          title: 'Soutenances',
          value: defenseStats['total']?.toString() ?? '0',
          subtitle: '${defenseStats['today'] ?? 0} aujourd\'hui',
          icon: Icons.school_outlined,
          color: Colors.green,
          onTap: () {
            Navigator.pushNamed(context, RouteNames.defenseList);
          },
        ),
        _StatCard(
          title: 'Salles',
          value: roomStats['total']?.toString() ?? '0',
          subtitle: '${roomStats['available'] ?? 0} disponibles',
          icon: Icons.meeting_room_outlined,
          color: Colors.orange,
          onTap: () {
            Navigator.pushNamed(context, RouteNames.roomList);
          },
        ),
        _StatCard(
          title: 'Taux remplissage',
          value: '${roomStats['availabilityRate'] ?? 0}%',
          subtitle: '${roomStats['totalCapacity'] ?? 0} places totales',
          icon: Icons.analytics_outlined,
          color: Colors.purple,
          onTap: () {
            // Naviguer vers les statistiques détaillées
          },
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Actions rapides',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.4,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _ActionCard(
              title: 'Ajouter étudiant',
              icon: Icons.person_add_alt_1,
              color: Colors.blue,
              route: RouteNames.addStudent,
            ),
            _ActionCard(
              title: 'Planifier soutenance',
              icon: Icons.calendar_month,
              color: Colors.green,
              route: RouteNames.addDefense,
            ),
            _ActionCard(
              title: 'Gérer salles',
              icon: Icons.room_preferences,
              color: Colors.orange,
              route: RouteNames.roomList,
            ),
            _ActionCard(
              title: 'Voir calendrier',
              icon: Icons.date_range,
              color: Colors.purple,
              route: RouteNames.defenseCalendar,
            ),
            _ActionCard(
              title: 'Gérer utilisateurs',
              icon: Icons.manage_accounts,
              color: Colors.red,
              route: RouteNames.userManagement,
            ),
            _ActionCard(
              title: 'Générer rapports',
              icon: Icons.assessment,
              color: Colors.teal,
              route: RouteNames.reports,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTodayDefenses(DefenseProvider defenseProvider) {
    final todayDefenses = defenseProvider.todayDefenses;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Soutenances aujourd\'hui',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (todayDefenses.isNotEmpty)
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, RouteNames.defenseList);
                },
                child: const Text('Voir tout'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (todayDefenses.isEmpty)
          const CustomCard(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Aucune soutenance prévue aujourd\'hui',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: todayDefenses.take(3).length,
            itemBuilder: (context, index) {
              final defense = todayDefenses[index];
              return CustomCard(
                margin: EdgeInsets.only(bottom: 12, top: index == 0 ? 0 : 0),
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    '${defense.formattedTime} • ${defense.statusText}',
                  ),
                  trailing: Chip(
                    label: Text(defense.defenseType),
                    backgroundColor: defense.status.color.withOpacity(0.1),
                  ),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      RouteNames.defenseDetail,
                      arguments: defense.id,
                    );
                  },
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildUpcomingDefenses(DefenseProvider defenseProvider) {
    final upcomingDefenses = defenseProvider.upcomingDefenses;
    
    if (upcomingDefenses.isEmpty) return const SizedBox();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Soutenances à venir',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.defenseCalendar);
              },
              child: const Text('Voir calendrier'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CustomCard(
          child: Column(
            children: upcomingDefenses.take(5).map((defense) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: defense.status.color.withOpacity(0.2),
                  child: Icon(
                    Icons.calendar_today,
                    color: defense.status.color,
                    size: 20,
                  ),
                ),
                title: Text(
                  defense.thesisTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${defense.formattedDate} ${defense.formattedTime}',
                ),
                trailing: Text(
                  defense.statusText,
                  style: TextStyle(
                    color: defense.status.color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    RouteNames.defenseDetail,
                    arguments: defense.id,
                  );
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentStudents(StudentProvider studentProvider) {
    final recentStudents = studentProvider.students.take(5).toList();
    
    if (recentStudents.isEmpty) return const SizedBox();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Derniers étudiants inscrits',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.studentList);
              },
              child: const Text('Voir tout'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CustomCard(
          child: Column(
            children: recentStudents.map((student) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.withOpacity(0.2),
                  child: Text(
                    student.initials,
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(student.fullName),
                subtitle: Text(
                  '${student.levelDisplay} • ${student.program ?? 'Non spécifié'}',
                ),
                trailing: Chip(
                  label: Text(student.averageGradeDisplay),
                  backgroundColor: student.isActive ? Colors.green.shade50 : Colors.grey.shade50,
                  labelStyle: TextStyle(
                    color: student.isActive ? Colors.green : Colors.grey,
                  ),
                ),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    RouteNames.studentDetail,
                    arguments: student.id,
                  );
                },
              );
            }).toList(),
          ),
        ),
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
  final VoidCallback? onTap;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomCard(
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
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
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
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final String route;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      onTap: () {
        Navigator.pushNamed(context, route);
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}