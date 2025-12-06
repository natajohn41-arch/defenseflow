import 'package:flutter/foundation.dart';
import '../models/room.dart';
import '../services/api/room_service.dart';

class RoomProvider with ChangeNotifier, DiagnosticableTreeMixin {
  final RoomService _roomService = RoomService();
  
  List<Room> _rooms = [];
  List<Room> _availableRooms = [];
  List<Room> _unavailableRooms = [];
  
  bool _isLoading = false;
  bool _isLoadingAvailability = false;
  
  String? _error;
  int _currentPage = 1;
  int _pageSize = 20;
  bool _hasMore = true;
  
  // Filtres
  String? _filterBuilding;
  RoomType? _filterType;
  RoomStatus? _filterStatus;
  int? _minCapacity;
  int? _maxCapacity;
  List<String>? _requiredEquipment;
  String? _searchQuery;
  
  List<Room> get rooms => _rooms;
  List<Room> get availableRooms => _availableRooms;
  List<Room> get unavailableRooms => _unavailableRooms;
  
  bool get isLoading => _isLoading;
  bool get isLoadingAvailability => _isLoadingAvailability;
  
  String? get error => _error;
  bool get hasMore => _hasMore;
  
  // Getters pour les filtres
  String? get filterBuilding => _filterBuilding;
  RoomType? get filterType => _filterType;
  RoomStatus? get filterStatus => _filterStatus;
  int? get minCapacity => _minCapacity;
  int? get maxCapacity => _maxCapacity;
  List<String>? get requiredEquipment => _requiredEquipment;
  String? get searchQuery => _searchQuery;

  // Chargement avec pagination
  Future<void> loadRooms({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _rooms = [];
      _hasMore = true;
    }
    
    if (!_hasMore && !refresh) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final newRooms = await _roomService.getRooms(
        page: _currentPage,
        pageSize: _pageSize,
        building: _filterBuilding,
        type: _filterType,
        status: _filterStatus,
        minCapacity: _minCapacity,
        maxCapacity: _maxCapacity,
        equipment: _requiredEquipment,
        searchQuery: _searchQuery,
      );
      
      if (newRooms.isEmpty) {
        _hasMore = false;
      } else {
        if (refresh) {
          _rooms = newRooms;
        } else {
          _rooms.addAll(newRooms);
        }
        _currentPage++;
        
        // Mettre à jour les sous-listes
        _updateFilteredLists();
      }
    } catch (e) {
      _error = 'Erreur lors du chargement des salles: $e';
      if (kDebugMode) {
        print('RoomProvider loadRooms error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mise à jour des listes filtrées
  void _updateFilteredLists() {
    _availableRooms = _rooms.where((room) => room.isAvailable).toList();
    _unavailableRooms = _rooms.where((room) => !room.isAvailable).toList();
  }

  // Récupération des salles disponibles pour une période
  Future<List<Room>> getAvailableRooms({
    required DateTime startTime,
    required int durationMinutes,
    DateTime? endTime,
    int? minCapacity,
    List<String>? requiredEquipment,
  }) async {
    _isLoadingAvailability = true;
    _error = null;
    notifyListeners();
    
    try {
      final calculatedEndTime = endTime ?? startTime.add(Duration(minutes: durationMinutes));
      
      final rooms = await _roomService.getAvailableRooms(
        startTime: startTime,
        endTime: calculatedEndTime,
        minCapacity: minCapacity,
        requiredEquipment: requiredEquipment,
      );
      
      return rooms;
    } catch (e) {
      _error = 'Erreur lors de la recherche des salles disponibles: $e';
      if (kDebugMode) {
        print('RoomProvider getAvailableRooms error: $e');
      }
      return [];
    } finally {
      _isLoadingAvailability = false;
      notifyListeners();
    }
  }

  // Vérification de disponibilité pour une salle spécifique
  Future<bool> checkRoomAvailability({
    required String roomId,
    required DateTime startTime,
    required int durationMinutes,
    DateTime? endTime,
  }) async {
    try {
      final calculatedEndTime = endTime ?? startTime.add(Duration(minutes: durationMinutes));
      
      return await _roomService.checkRoomAvailability(
        roomId: roomId,
        startTime: startTime,
        endTime: calculatedEndTime,
      );
    } catch (e) {
      if (kDebugMode) {
        print('RoomProvider checkRoomAvailability error: $e');
      }
      return false;
    }
  }

  // CRUD Operations
  Future<Room?> addRoom(Room room) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final createdRoom = await _roomService.createRoom(room);
      if (createdRoom != null) {
        _rooms.insert(0, createdRoom);
        _updateFilteredLists();
        notifyListeners();
      }
      return createdRoom;
    } catch (e) {
      _error = 'Erreur lors de l\'ajout: $e';
      if (kDebugMode) {
        print('RoomProvider addRoom error: $e');
      }
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Room?> updateRoom(Room room) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final updatedRoom = await _roomService.updateRoom(room.id, room);
      if (updatedRoom != null) {
        final index = _rooms.indexWhere((r) => r.id == room.id);
        if (index != -1) {
          _rooms[index] = updatedRoom;
          _updateFilteredLists();
          notifyListeners();
        }
      }
      return updatedRoom;
    } catch (e) {
      _error = 'Erreur lors de la modification: $e';
      if (kDebugMode) {
        print('RoomProvider updateRoom error: $e');
      }
      return null;
    } finally {
      _isLoading = false;
    }
  }

  Future<bool> deleteRoom(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final success = await _roomService.deleteRoom(id);
      if (success) {
        _rooms.removeWhere((room) => room.id == id);
        _updateFilteredLists();
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Erreur lors de la suppression: $e';
      if (kDebugMode) {
        print('RoomProvider deleteRoom error: $e');
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Recherche et filtres
  void setFilterBuilding(String? building) {
    _filterBuilding = building;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setFilterType(RoomType? type) {
    _filterType = type;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setFilterStatus(RoomStatus? status) {
    _filterStatus = status;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setCapacityRange(int? min, int? max) {
    _minCapacity = min;
    _maxCapacity = max;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setRequiredEquipment(List<String>? equipment) {
    _requiredEquipment = equipment;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setSearchQuery(String? query) {
    _searchQuery = query;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void clearFilters() {
    _filterBuilding = null;
    _filterType = null;
    _filterStatus = null;
    _minCapacity = null;
    _maxCapacity = null;
    _requiredEquipment = null;
    _searchQuery = null;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  // Méthodes utilitaires
  Room? getRoomById(String id) {
    try {
      return _rooms.firstWhere((room) => room.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Room> getRoomsByBuilding(String building) {
    return _rooms.where((room) => room.building == building).toList();
  }

  List<Room> getRoomsByType(RoomType type) {
    return _rooms.where((room) => room.type == type).toList();
  }

  List<Room> getRoomsByStatus(RoomStatus status) {
    return _rooms.where((room) => room.status == status).toList();
  }

  List<Room> searchRooms(String query) {
    if (query.isEmpty) return _rooms;
    
    final lowercaseQuery = query.toLowerCase();
    return _rooms.where((room) {
      return room.name.toLowerCase().contains(lowercaseQuery) ||
             room.building.toLowerCase().contains(lowercaseQuery) ||
             (room.description?.toLowerCase().contains(lowercaseQuery) ?? false) ||
             room.equipment.any((equipment) => equipment.toLowerCase().contains(lowercaseQuery));
    }).toList();
  }

  List<Room> filterRoomsByCapacity(int capacity) {
    return _rooms.where((room) => room.capacity >= capacity).toList();
  }

  List<Room> filterRoomsByEquipment(List<String> equipmentList) {
    return _rooms.where((room) {
      return equipmentList.every((equipment) => room.equipment.contains(equipment));
    }).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Statistiques
  Map<String, dynamic> getStats() {
    final total = _rooms.length;
    final available = _rooms.where((r) => r.isAvailable).length;
    final unavailable = total - available;
    
    final byType = <RoomType, int>{};
    final byBuilding = <String, int>{};
    final byStatus = <RoomStatus, int>{};
    
    for (final room in _rooms) {
      byType[room.type] = (byType[room.type] ?? 0) + 1;
      byBuilding[room.building] = (byBuilding[room.building] ?? 0) + 1;
      byStatus[room.status] = (byStatus[room.status] ?? 0) + 1;
    }
    
    // Capacité totale
    final totalCapacity = _rooms.fold(0, (sum, room) => sum + room.capacity);
    final avgCapacity = total > 0 ? (totalCapacity / total).round() : 0;
    
    return {
      'total': total,
      'available': available,
      'unavailable': unavailable,
      'availabilityRate': total > 0 ? (available / total * 100).round() : 0,
      'totalCapacity': totalCapacity,
      'avgCapacity': avgCapacity,
      'byType': byType,
      'byBuilding': byBuilding,
      'byStatus': byStatus,
    };
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('roomsCount', _rooms.length));
    properties.add(DiagnosticsProperty<bool>('isLoading', _isLoading));
    properties.add(DiagnosticsProperty<bool>('hasMore', _hasMore));
    properties.add(StringProperty('error', _error));
    properties.add(IntProperty('currentPage', _currentPage));
    properties.add(EnumProperty('filterType', _filterType));
    properties.add(EnumProperty('filterStatus', _filterStatus));
    properties.add(StringProperty('filterBuilding', _filterBuilding));
  }
}