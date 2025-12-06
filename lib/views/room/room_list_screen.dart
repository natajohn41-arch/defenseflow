import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/room_provider.dart';
import '../../models/room.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/room/room_card.dart';

class RoomListScreen extends StatefulWidget {
  const RoomListScreen({super.key});

  @override
  State<RoomListScreen> createState() => _RoomListScreenState();
}

class _RoomListScreenState extends State<RoomListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  RoomStatus? _selectedStatus;
  RoomType? _selectedType;
  Timer? _debounceTimer;
  
  @override
  void initState() {
    super.initState();
    _loadRooms();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }
  
  Future<void> _loadRooms() async {
    final provider = context.read<RoomProvider>();
    await provider.loadRooms(refresh: true);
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
  
  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedStatus = null;
      _selectedType = null;
    });
    _searchController.clear();
  }
  
  Future<void> _showFiltersDialog() async {
    final result = await showDialog<Map<String, dynamic>?>(
      context: context,
      builder: (context) => FiltersDialog(
        initialStatus: _selectedStatus,
        initialType: _selectedType,
      ),
    );
    
    if (result != null && mounted) {
      setState(() {
        _selectedStatus = result['status'] as RoomStatus?;
        _selectedType = result['type'] as RoomType?;
      });
    }
  }
  
  List<Room> _filterRooms(List<Room> rooms) {
    List<Room> filtered = List.from(rooms);
    
    // Filtre par recherche
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((room) {
        return room.name.toLowerCase().contains(_searchQuery) ||
               room.building.toLowerCase().contains(_searchQuery) ||
               room.equipmentText.toLowerCase().contains(_searchQuery) ||
               room.type.displayName.toLowerCase().contains(_searchQuery);
      }).toList();
    }
    
    // Filtre par statut
    if (_selectedStatus != null) {
      filtered = filtered.where((room) => room.status == _selectedStatus).toList();
    }
    
    // Filtre par type
    if (_selectedType != null) {
      filtered = filtered.where((room) => room.type == _selectedType).toList();
    }
    
    // Tri: d'abord par disponibilité, puis par capacité
    filtered.sort((a, b) {
      // Priorité aux salles disponibles
      if (a.isAvailable != b.isAvailable) {
        return b.isAvailable ? 1 : -1;
      }
      // Puis par capacité (décroissant)
      return b.capacity.compareTo(a.capacity);
    });
    
    return filtered;
  }
  
  void _navigateToAddRoom() {
    // TODO: Implémenter la navigation vers l'ajout de salle
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fonctionnalité d\'ajout de salle (à implémenter)'),
        duration: Duration(seconds: 2),
      ),
    );
  }
  
  void _navigateToRoomDetails(Room room) {
    // TODO: Implémenter la navigation vers les détails de la salle
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Détails de ${room.name} (à implémenter)'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  void _navigateToEditRoom(Room room) {
    // TODO: Implémenter la navigation vers l'édition de la salle
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Édition de ${room.name} (à implémenter)'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  Future<void> _toggleRoomAvailability(RoomProvider provider, Room room) async {
    final newStatus = room.status == RoomStatus.available
        ? RoomStatus.unavailable
        : RoomStatus.available;
    
    final updatedRoom = room.copyWith(status: newStatus);
    await provider.updateRoom(updatedRoom);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${room.name} est maintenant ${newStatus.displayName.toLowerCase()}',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
  
  Future<void> _refreshRooms() async {
    final provider = context.read<RoomProvider>();
    await provider.loadRooms(refresh: true);
  }
  
  int _countAvailableRooms(List<Room> rooms) {
    return rooms.where((room) => room.isAvailable).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Gestion des salles',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir',
            onPressed: _refreshRooms,
          ),
        ],
      ),
      body: Consumer<RoomProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.rooms.isEmpty) {
            return const LoadingIndicator(message: 'Chargement des salles...');
          }
          
          final filteredRooms = _filterRooms(provider.rooms);
          final availableCount = _countAvailableRooms(provider.rooms);
          
          return Column(
            children: [
              // Section de recherche et statistiques
              _buildSearchAndStatsSection(provider.rooms.length, availableCount),
              
              // Filtres actifs
              if (_hasActiveFilters()) _buildActiveFiltersSection(),
              
              // Liste des salles
              Expanded(
                child: _buildRoomsList(provider, filteredRooms),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddRoom,
        tooltip: 'Ajouter une salle',
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
    );
  }
  
  Widget _buildSearchAndStatsSection(int totalRooms, int availableCount) {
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
          // Statistiques
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatCard(
                icon: Icons.meeting_room,
                value: totalRooms.toString(),
                label: 'Salles',
                color: Colors.blue,
              ),
              _buildStatCard(
                icon: Icons.check_circle,
                value: availableCount.toString(),
                label: 'Disponibles',
                color: Colors.green,
              ),
              _buildStatCard(
                icon: Icons.person,
                value: '120',
                label: 'Capacité max',
                color: Colors.orange,
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Barre de recherche et filtres
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Rechercher une salle...',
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
              ),
              
              const SizedBox(width: 12),
              
              // Bouton filtre
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Badge(
                    isLabelVisible: _hasActiveFilters(),
                    child: const Icon(Icons.filter_list),
                  ),
                  tooltip: 'Filtres',
                  onPressed: _showFiltersDialog,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  bool _hasActiveFilters() {
    return _searchQuery.isNotEmpty || _selectedStatus != null || _selectedType != null;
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
                if (_searchQuery.isNotEmpty)
                  Chip(
                    label: Text('Recherche: "$_searchQuery"'),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  ),
                if (_selectedStatus != null)
                  Chip(
                    label: Text(_selectedStatus!.displayName),
                    backgroundColor: _selectedStatus!.color.withOpacity(0.2),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => setState(() => _selectedStatus = null),
                  ),
                if (_selectedType != null)
                  Chip(
                    label: Text(_selectedType!.displayName),
                    avatar: Icon(_selectedType!.icon, size: 16),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => setState(() => _selectedType = null),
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
  
  Widget _buildRoomsList(RoomProvider provider, List<Room> rooms) {
    if (rooms.isEmpty) {
      return EmptyState(
        title: _buildEmptyStateTitle(),
        message: _buildEmptyStateMessage(),
        icon: Icons.meeting_room,
        actionButton: ElevatedButton(
          onPressed: _navigateToAddRoom,
          child: const Text('Ajouter une salle'),
        ),
        secondaryActionButton: _hasActiveFilters()
            ? TextButton(
                onPressed: _clearFilters,
                child: const Text('Effacer les filtres'),
              )
            : null,
      );
    }
    
    return RefreshIndicator(
      onRefresh: _refreshRooms,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: rooms.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final room = rooms[index];
          return RoomCard(
            room: room,
            onTap: () => _navigateToRoomDetails(room),
            onEdit: () => _navigateToEditRoom(room),
            onToggleAvailability: () => _toggleRoomAvailability(provider, room),
          );
        },
      ),
    );
  }
  
  String _buildEmptyStateTitle() {
    if (_hasActiveFilters()) return 'Aucune salle trouvée';
    return 'Aucune salle enregistrée';
  }
  
  String _buildEmptyStateMessage() {
    if (_hasActiveFilters()) {
      return 'Aucune salle ne correspond à vos critères de recherche';
    }
    return 'Commencez par ajouter votre première salle';
  }
}

// Dialog pour les filtres
class FiltersDialog extends StatefulWidget {
  final RoomStatus? initialStatus;
  final RoomType? initialType;
  
  const FiltersDialog({
    super.key,
    this.initialStatus,
    this.initialType,
  });
  
  @override
  State<FiltersDialog> createState() => _FiltersDialogState();
}

class _FiltersDialogState extends State<FiltersDialog> {
  RoomStatus? _selectedStatus;
  RoomType? _selectedType;
  
  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
    _selectedType = widget.initialType;
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filtrer les salles'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Filtre par statut
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Statut',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RoomStatus.values.map((status) {
                final isSelected = _selectedStatus == status;
                return FilterChip(
                  label: Text(status.displayName),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedStatus = selected ? status : null;
                    });
                  },
                  checkmarkColor: Colors.white,
                  selectedColor: status.color,
                  backgroundColor: status.color.withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                  ),
                  avatar: Icon(status.icon, size: 16,
                    color: isSelected ? Colors.white : status.color),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 24),
            
            // Filtre par type
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Type de salle',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RoomType.values.map((type) {
                final isSelected = _selectedType == type;
                return FilterChip(
                  label: Text(type.displayName),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedType = selected ? type : null;
                    });
                  },
                  checkmarkColor: Colors.white,
                  selectedColor: Colors.blue,
                  backgroundColor: Colors.blue.withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                  ),
                  avatar: Icon(type.icon, size: 16,
                    color: isSelected ? Colors.white : Colors.blue),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () {
            setState(() {
              _selectedStatus = null;
              _selectedType = null;
            });
          },
          child: const Text('Réinitialiser'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, {
              'status': _selectedStatus,
              'type': _selectedType,
            });
          },
          child: const Text('Appliquer'),
        ),
      ],
    );
  }
}