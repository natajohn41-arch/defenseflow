import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/defense_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/defense/defense_card.dart';
import '../../constants/route_names.dart';

class DefenseListScreen extends StatefulWidget {
  const DefenseListScreen({Key? key}) : super(key: key);

  @override
  State<DefenseListScreen> createState() => _DefenseListScreenState();
}

class _DefenseListScreenState extends State<DefenseListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  
  String _searchQuery = '';
  DefenseStatus? _filterStatus;
  String? _filterRoomId;
  String? _filterStudentId;
  
  bool _showFilters = false;
  DateTime? _filterDate;
  
  final List<DefenseStatus> _statusOptions = DefenseStatus.values;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    try {
      final provider = context.read<DefenseProvider>();
      await provider.loadDefenses(refresh: true);
      await provider.loadTodayDefenses();
    } catch (e) {
      if (kDebugMode) {
        print('DefenseListScreen loadInitialData error: $e');
      }
    }
  }

  Future<void> _refreshData() async {
    final provider = context.read<DefenseProvider>();
    await provider.loadDefenses(refresh: true);
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      final provider = context.read<DefenseProvider>();
      if (!provider.isLoading && provider.hasMore) {
        provider.loadDefenses();
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() => _searchQuery = query);
    final provider = context.read<DefenseProvider>();
    provider.setSearchQuery(query.isNotEmpty ? query : null);
    provider.loadDefenses(refresh: true);
  }

  void _applyFilters() {
    final provider = context.read<DefenseProvider>();
    provider
      ..setFilterStatus(_filterStatus)
      ..setFilterRoomId(_filterRoomId)
      ..setFilterStudentId(_filterStudentId)
      ..setFilterDate(_filterDate);
    
    provider.loadDefenses(refresh: true);
    setState(() => _showFilters = false);
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _filterStatus = null;
      _filterRoomId = null;
      _filterStudentId = null;
      _filterDate = null;
    });
    
    final provider = context.read<DefenseProvider>();
    provider.clearFilters();
    provider.loadDefenses(refresh: true);
  }

  void _navigateToAddDefense() {
    Navigator.pushNamed(context, RouteNames.addDefense);
  }

  void _navigateToCalendar() {
    Navigator.pushNamed(context, RouteNames.defenseCalendar);
  }

  @override
  Widget build(BuildContext context) {
    final defenseProvider = context.watch<DefenseProvider>();
    final defenses = defenseProvider.defenses;
    final filteredCount = defenses.length;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Liste des soutenances',
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              setState(() => _showFilters = !_showFilters);
            },
            tooltip: 'Filtres',
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _navigateToCalendar,
            tooltip: 'Calendrier',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToAddDefense,
            tooltip: 'Ajouter une soutenance',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: defenseProvider.isLoading ? null : _refreshData,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Rechercher une soutenance...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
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

          // Filtres (conditionnel)
          if (_showFilters) _buildFiltersSection(),

          // En-tête avec statistiques
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Soutenances ($filteredCount)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_filterStatus != null ||
                    _filterDate != null ||
                    _searchQuery.isNotEmpty)
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text('Effacer les filtres'),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Liste des soutenances
          Expanded(
            child: _buildDefensesList(defenseProvider, defenses),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filtres',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // Filtre par statut
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Statut',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _statusOptions.map((status) {
                    return FilterChip(
                      label: Text(status.displayName),
                      selected: _filterStatus == status,
                      onSelected: (selected) {
                        setState(() {
                          _filterStatus = selected ? status : null;
                        });
                      },
                      backgroundColor: status.color.withOpacity(0.1),
                      selectedColor: status.color,
                      labelStyle: TextStyle(
                        color: _filterStatus == status
                            ? Colors.white
                            : Colors.black87,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Boutons d'action
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clearFilters,
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    child: const Text('Appliquer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefensesList(DefenseProvider provider, List<Defense> defenses) {
    if (provider.isLoading && defenses.isEmpty) {
      return const LoadingIndicator(message: 'Chargement des soutenances...');
    }

    if (defenses.isEmpty) {
      return EmptyState(
        title: _searchQuery.isEmpty && _filterStatus == null
            ? 'Aucune soutenance'
            : 'Aucun résultat',
        message: _searchQuery.isEmpty && _filterStatus == null
            ? 'Ajoutez votre première soutenance'
            : 'Aucune soutenance ne correspond à votre recherche',
        icon: Icons.schedule,
        actionButton: ElevatedButton.icon(
          onPressed: _navigateToAddDefense,
          icon: const Icon(Icons.add),
          label: const Text('Ajouter une soutenance'),
        ),
        secondaryActionButton: _searchQuery.isNotEmpty || _filterStatus != null
            ? TextButton(
                onPressed: _clearFilters,
                child: const Text('Effacer les filtres'),
              )
            : null,
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: defenses.length + (provider.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < defenses.length) {
            final defense = defenses[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: DefenseCard(
                defense: defense,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    RouteNames.defenseDetail,
                    arguments: defense.id,
                  );
                },
                showStudentInfo: true,
                showRoomInfo: true,
                showStatusChip: true,
              ),
            );
          } else {
            return provider.isLoading
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                : const SizedBox();
          }
        },
      ),
    );
  }
}