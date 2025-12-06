import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/student_provider.dart';
import '../../models/student.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/student/student_card.dart';
import '../../utils/date_formatters.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedProgram;
  String? _selectedLevel;
  StudentStatus? _selectedStatus;
  Timer? _debounceTimer;
  
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadStudents();
  }
  
  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }
  
  Future<void> _loadStudents() async {
    final provider = context.read<StudentProvider>();
    await provider.loadStudents();
  }
  
  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      final provider = context.read<StudentProvider>();
      if (!provider.isLoading && provider.hasMore) {
        provider.loadMoreStudents();
      }
    }
  }
  
  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _searchQuery = query.trim().toLowerCase();
        });
      }
    });
  }
  
  List<Student> _filterStudents(List<Student> students) {
    List<Student> filtered = students;
    
    // Filtre par recherche
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((student) {
        final fullName = student.fullName.toLowerCase();
        final studentNumber = student.studentNumber?.toLowerCase() ?? '';
        final program = student.program?.toLowerCase() ?? '';
        final email = student.email?.toLowerCase() ?? '';
        
        return fullName.contains(_searchQuery) ||
               studentNumber.contains(_searchQuery) ||
               program.contains(_searchQuery) ||
               email.contains(_searchQuery);
      }).toList();
    }
    
    // Filtre par programme
    if (_selectedProgram != null) {
      filtered = filtered.where((student) => student.program == _selectedProgram).toList();
    }
    
    // Filtre par niveau
    if (_selectedLevel != null) {
      filtered = filtered.where((student) => student.level == _selectedLevel).toList();
    }
    
    // Filtre par statut
    if (_selectedStatus != null) {
      filtered = filtered.where((student) => student.status == _selectedStatus).toList();
    }
    
    // Tri par nom puis prénom
    filtered.sort((a, b) {
      final nameComparison = a.lastName.compareTo(b.lastName);
      if (nameComparison != 0) return nameComparison;
      return a.firstName.compareTo(b.firstName);
    });
    
    return filtered;
  }
  
  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedProgram = null;
      _selectedLevel = null;
      _selectedStatus = null;
    });
    _searchController.clear();
  }
  
  List<String> _getPrograms(List<Student> students) {
    final programs = students
        .where((student) => student.program != null)
        .map((student) => student.program!)
        .toSet()
        .toList();
    programs.sort();
    return programs;
  }
  
  List<String> _getLevels(List<Student> students) {
    final levels = students
        .where((student) => student.level != null)
        .map((student) => student.level!)
        .toSet()
        .toList();
    levels.sort();
    return levels;
  }
  
  void _navigateToAddStudent() {
    Navigator.pushNamed(context, '/students/add');
  }
  
  void _navigateToStudentDetail(Student student) {
    Navigator.pushNamed(
      context,
      '/students/detail',
      arguments: student,
    );
  }
  
  void _navigateToEditStudent(Student student) {
    Navigator.pushNamed(
      context,
      '/students/edit',
      arguments: student,
    );
  }
  
  Future<void> _showFiltersDialog() async {
    final provider = context.read<StudentProvider>();
    final programs = _getPrograms(provider.students);
    final levels = _getLevels(provider.students);
    
    final result = await showDialog<Map<String, dynamic>?>(
      context: context,
      builder: (context) => StudentFiltersDialog(
        programs: programs,
        levels: levels,
        selectedProgram: _selectedProgram,
        selectedLevel: _selectedLevel,
        selectedStatus: _selectedStatus,
      ),
    );
    
    if (result != null && mounted) {
      setState(() {
        _selectedProgram = result['program'];
        _selectedLevel = result['level'];
        _selectedStatus = result['status'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Étudiants',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir',
            onPressed: _loadStudents,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Ajouter un étudiant',
            onPressed: _navigateToAddStudent,
          ),
        ],
      ),
      body: Consumer<StudentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.students.isEmpty) {
            return const LoadingIndicator(message: 'Chargement des étudiants...');
          }
          
          final filteredStudents = _filterStudents(provider.students);
          
          return Column(
            children: [
              // Section recherche et filtres
              _buildSearchAndFiltersSection(provider.students.length, filteredStudents.length),
              
              // Filtres actifs
              if (_hasActiveFilters()) _buildActiveFiltersSection(),
              
              // Statistiques
              if (filteredStudents.isNotEmpty) _buildStatsSection(filteredStudents),
              
              // Liste des étudiants
              Expanded(
                child: _buildStudentsList(provider, filteredStudents),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddStudent,
        tooltip: 'Ajouter un étudiant',
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
    );
  }
  
  Widget _buildSearchAndFiltersSection(int totalCount, int filteredCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Barre de recherche
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Rechercher un étudiant...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Effacer la recherche',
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
                vertical: 14,
              ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Filtres rapides
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showFiltersDialog,
                  icon: Badge(
                    isLabelVisible: _hasActiveFilters(),
                    child: const Icon(Icons.filter_list, size: 16),
                  ),
                  label: const Text('Filtres'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              Chip(
                label: Text('$filteredCount/$totalCount'),
                backgroundColor: Colors.blue[100],
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  bool _hasActiveFilters() {
    return _selectedProgram != null || 
           _selectedLevel != null || 
           _selectedStatus != null;
  }
  
  Widget _buildActiveFiltersSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.grey[50],
      child: Row(
        children: [
          const Icon(Icons.filter_alt, size: 16, color: Colors.blue),
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (_selectedProgram != null)
                  Chip(
                    label: Text(_selectedProgram!),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => setState(() => _selectedProgram = null),
                  ),
                if (_selectedLevel != null)
                  Chip(
                    label: Text(_selectedLevel!),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => setState(() => _selectedLevel = null),
                  ),
                if (_selectedStatus != null)
                  Chip(
                    label: Text(_getStatusText(_selectedStatus!)),
                    backgroundColor: _getStatusColor(_selectedStatus!).withOpacity(0.2),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => setState(() => _selectedStatus = null),
                  ),
              ],
            ),
          ),
          if (_hasActiveFilters())
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Effacer tout'),
            ),
        ],
      ),
    );
  }
  
  Widget _buildStatsSection(List<Student> students) {
    final activeCount = students.where((s) => s.status == StudentStatus.active).length;
    final graduatedCount = students.where((s) => s.status == StudentStatus.graduated).length;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            value: students.length,
            label: 'Total',
            color: Colors.blue,
          ),
          _buildStatItem(
            value: activeCount,
            label: 'Actifs',
            color: Colors.green,
          ),
          _buildStatItem(
            value: graduatedCount,
            label: 'Diplômés',
            color: Colors.purple,
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatItem({
    required int value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
  
  Widget _buildStudentsList(StudentProvider provider, List<Student> students) {
    if (students.isEmpty) {
      return EmptyState(
        title: _buildEmptyStateTitle(),
        message: _buildEmptyStateMessage(),
        icon: Icons.people,
        actionButton: ElevatedButton(
          onPressed: _navigateToAddStudent,
          child: const Text('Ajouter un étudiant'),
        ),
        secondaryActionButton: _hasActiveFilters() || _searchQuery.isNotEmpty
            ? TextButton(
                onPressed: _clearFilters,
                child: const Text('Effacer les filtres'),
              )
            : null,
      );
    }
    
    return RefreshIndicator(
      onRefresh: _loadStudents,
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: students.length + (provider.hasMore ? 1 : 0),
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index >= students.length) {
            return provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : const SizedBox.shrink();
          }
          
          final student = students[index];
          
          return StudentCard(
            student: student,
            onTap: () => _navigateToStudentDetail(student),
            onEdit: () => _navigateToEditStudent(student),
            onDelete: () => _showDeleteDialog(provider, student),
            showDetails: true,
          );
        },
      ),
    );
  }
  
  String _buildEmptyStateTitle() {
    if (_searchQuery.isNotEmpty) return 'Aucun étudiant trouvé';
    if (_hasActiveFilters()) return 'Aucun étudiant correspondant';
    return 'Aucun étudiant enregistré';
  }
  
  String _buildEmptyStateMessage() {
    if (_searchQuery.isNotEmpty) {
      return 'Aucun étudiant ne correspond à votre recherche';
    }
    if (_hasActiveFilters()) {
      return 'Aucun étudiant ne correspond à vos critères de filtrage';
    }
    return 'Commencez par ajouter votre premier étudiant';
  }
  
  String _getStatusText(StudentStatus status) {
    switch (status) {
      case StudentStatus.active: return 'Actif';
      case StudentStatus.inactive: return 'Inactif';
      case StudentStatus.graduated: return 'Diplômé';
      case StudentStatus.suspended: return 'Suspendu';
      case StudentStatus.withdrawn: return 'Retiré';
    }
  }
  
  Color _getStatusColor(StudentStatus status) {
    switch (status) {
      case StudentStatus.active: return Colors.green;
      case StudentStatus.inactive: return Colors.orange;
      case StudentStatus.graduated: return Colors.purple;
      case StudentStatus.suspended: return Colors.red;
      case StudentStatus.withdrawn: return Colors.grey;
    }
  }
  
  void _showDeleteDialog(StudentProvider provider, Student student) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer l\'étudiant'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer ${student.fullName} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deleteStudent(student.id);
              
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${student.fullName} a été supprimé'),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  ),
                );
              } else if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Erreur lors de la suppression'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}

// Dialog pour les filtres
class StudentFiltersDialog extends StatefulWidget {
  final List<String> programs;
  final List<String> levels;
  final String? selectedProgram;
  final String? selectedLevel;
  final StudentStatus? selectedStatus;
  
  const StudentFiltersDialog({
    super.key,
    required this.programs,
    required this.levels,
    this.selectedProgram,
    this.selectedLevel,
    this.selectedStatus,
  });
  
  @override
  State<StudentFiltersDialog> createState() => _StudentFiltersDialogState();
}

class _StudentFiltersDialogState extends State<StudentFiltersDialog> {
  String? _selectedProgram;
  String? _selectedLevel;
  StudentStatus? _selectedStatus;
  
  @override
  void initState() {
    super.initState();
    _selectedProgram = widget.selectedProgram;
    _selectedLevel = widget.selectedLevel;
    _selectedStatus = widget.selectedStatus;
  }
  
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filtrer les étudiants',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Filtre par programme
              if (widget.programs.isNotEmpty) ...[
                const Text(
                  'Programme',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('Tous'),
                      selected: _selectedProgram == null,
                      onSelected: (selected) {
                        setState(() => _selectedProgram = null);
                      },
                    ),
                    ...widget.programs.map((program) {
                      final isSelected = _selectedProgram == program;
                      return FilterChip(
                        label: Text(program),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() => _selectedProgram = selected ? program : null);
                        },
                      );
                    }).toList(),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              
              // Filtre par niveau
              if (widget.levels.isNotEmpty) ...[
                const Text(
                  'Niveau',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('Tous'),
                      selected: _selectedLevel == null,
                      onSelected: (selected) {
                        setState(() => _selectedLevel = null);
                      },
                    ),
                    ...widget.levels.map((level) {
                      final isSelected = _selectedLevel == level;
                      return FilterChip(
                        label: Text(level),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() => _selectedLevel = selected ? level : null);
                        },
                      );
                    }).toList(),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              
              // Filtre par statut
              const Text(
                'Statut',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Tous'),
                    selected: _selectedStatus == null,
                    onSelected: (selected) {
                      setState(() => _selectedStatus = null);
                    },
                  ),
                  ...StudentStatus.values.map((status) {
                    final isSelected = _selectedStatus == status;
                    return FilterChip(
                      label: Text(_getStatusText(status)),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() => _selectedStatus = selected ? status : null);
                      },
                      backgroundColor: _getStatusColor(status).withOpacity(0.1),
                      selectedColor: _getStatusColor(status).withOpacity(0.3),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    );
                  }).toList(),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Boutons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('Annuler'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, {
                          'program': _selectedProgram,
                          'level': _selectedLevel,
                          'status': _selectedStatus,
                        });
                      },
                      child: const Text('Appliquer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  String _getStatusText(StudentStatus status) {
    switch (status) {
      case StudentStatus.active: return 'Actif';
      case StudentStatus.inactive: return 'Inactif';
      case StudentStatus.graduated: return 'Diplômé';
      case StudentStatus.suspended: return 'Suspendu';
      case StudentStatus.withdrawn: return 'Retiré';
    }
  }
  
  Color _getStatusColor(StudentStatus status) {
    switch (status) {
      case StudentStatus.active: return Colors.green;
      case StudentStatus.inactive: return Colors.orange;
      case StudentStatus.graduated: return Colors.purple;
      case StudentStatus.suspended: return Colors.red;
      case StudentStatus.withdrawn: return Colors.grey;
    }
  }
} 