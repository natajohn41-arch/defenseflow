import 'package:flutter/foundation.dart';
import '../models/defense.dart';
import '../services/api/defense_service.dart';

class DefenseProvider with ChangeNotifier, DiagnosticableTreeMixin {
  final DefenseService _defenseService = DefenseService();
  
  List<Defense> _defenses = [];
  List<Defense> _todayDefenses = [];
  List<Defense> _upcomingDefenses = [];
  List<Defense> _pastDefenses = [];
  
  bool _isLoading = false;
  bool _isLoadingToday = false;
  bool _isLoadingUpcoming = false;
  
  String? _error;
  int _currentPage = 1;
  int _pageSize = 20;
  bool _hasMore = true;
  
  // Filtres
  DateTime? _filterDate;
  String? _filterRoomId;
  String? _filterStudentId;
  String? _filterProfessorId;
  DefenseStatus? _filterStatus;
  String? _searchQuery;
  
  List<Defense> get defenses => _defenses;
  List<Defense> get todayDefenses => _todayDefenses;
  List<Defense> get upcomingDefenses => _upcomingDefenses;
  List<Defense> get pastDefenses => _pastDefenses;
  
  bool get isLoading => _isLoading;
  bool get isLoadingToday => _isLoadingToday;
  bool get isLoadingUpcoming => _isLoadingUpcoming;
  
  String? get error => _error;
  bool get hasMore => _hasMore;
  
  // Getters pour les filtres
  DateTime? get filterDate => _filterDate;
  String? get filterRoomId => _filterRoomId;
  String? get filterStudentId => _filterStudentId;
  String? get filterProfessorId => _filterProfessorId;
  DefenseStatus? get filterStatus => _filterStatus;
  String? get searchQuery => _searchQuery;

  // Chargement avec pagination
  Future<void> loadDefenses({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _defenses = [];
      _hasMore = true;
    }
    
    if (!_hasMore && !refresh) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final newDefenses = await _defenseService.getDefenses(
        page: _currentPage,
        pageSize: _pageSize,
        date: _filterDate,
        roomId: _filterRoomId,
        studentId: _filterStudentId,
        professorId: _filterProfessorId,
        status: _filterStatus,
        searchQuery: _searchQuery,
      );
      
      if (newDefenses.isEmpty) {
        _hasMore = false;
      } else {
        if (refresh) {
          _defenses = newDefenses;
        } else {
          _defenses.addAll(newDefenses);
        }
        _currentPage++;
        
        // Mettre à jour les sous-listes
        _updateFilteredLists();
      }
    } catch (e) {
      _error = 'Erreur lors du chargement des soutenances: $e';
      if (kDebugMode) {
        print('DefenseProvider loadDefenses error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Chargement des soutenances du jour
  Future<void> loadTodayDefenses() async {
    _isLoadingToday = true;
    _error = null;
    notifyListeners();
    
    try {
      final now = DateTime.now();
      _todayDefenses = await _defenseService.getDefensesByDate(now);
    } catch (e) {
      _error = 'Erreur lors du chargement des soutenances du jour: $e';
      if (kDebugMode) {
        print('DefenseProvider loadTodayDefenses error: $e');
      }
    } finally {
      _isLoadingToday = false;
      notifyListeners();
    }
  }

  // Chargement des soutenances à venir
  Future<void> loadUpcomingDefenses({int daysAhead = 30}) async {
    _isLoadingUpcoming = true;
    _error = null;
    notifyListeners();
    
    try {
      final now = DateTime.now();
      final endDate = now.add(Duration(days: daysAhead));
      _upcomingDefenses = await _defenseService.getDefensesInRange(now, endDate);
    } catch (e) {
      _error = 'Erreur lors du chargement des soutenances à venir: $e';
      if (kDebugMode) {
        print('DefenseProvider loadUpcomingDefenses error: $e');
      }
    } finally {
      _isLoadingUpcoming = false;
      notifyListeners();
    }
  }

  // Mise à jour des listes filtrées
  void _updateFilteredLists() {
    final now = DateTime.now();
    
    _todayDefenses = _defenses.where((defense) {
      return defense.isToday;
    }).toList();
    
    _upcomingDefenses = _defenses.where((defense) {
      return defense.scheduledDate.isAfter(now);
    }).toList();
    
    _pastDefenses = _defenses.where((defense) {
      return defense.scheduledDate.isBefore(now);
    }).toList();
  }

  // CRUD Operations
  Future<Defense?> addDefense(Defense defense) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final createdDefense = await _defenseService.createDefense(defense);
      if (createdDefense != null) {
        _defenses.insert(0, createdDefense);
        _updateFilteredLists();
        notifyListeners();
      }
      return createdDefense;
    } catch (e) {
      _error = 'Erreur lors de l\'ajout: $e';
      if (kDebugMode) {
        print('DefenseProvider addDefense error: $e');
      }
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Defense?> updateDefense(Defense defense) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final updatedDefense = await _defenseService.updateDefense(defense.id, defense);
      if (updatedDefense != null) {
        final index = _defenses.indexWhere((d) => d.id == defense.id);
        if (index != -1) {
          _defenses[index] = updatedDefense;
          _updateFilteredLists();
          notifyListeners();
        }
      }
      return updatedDefense;
    } catch (e) {
      _error = 'Erreur lors de la modification: $e';
      if (kDebugMode) {
        print('DefenseProvider updateDefense error: $e');
      }
      return null;
    } finally {
      _isLoading = false;
    }
  }

  Future<bool> deleteDefense(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final success = await _defenseService.deleteDefense(id);
      if (success) {
        _defenses.removeWhere((defense) => defense.id == id);
        _updateFilteredLists();
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Erreur lors de la suppression: $e';
      if (kDebugMode) {
        print('DefenseProvider deleteDefense error: $e');
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Recherche et filtres
  void setFilterDate(DateTime? date) {
    _filterDate = date;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setFilterRoomId(String? roomId) {
    _filterRoomId = roomId;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setFilterStudentId(String? studentId) {
    _filterStudentId = studentId;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setFilterProfessorId(String? professorId) {
    _filterProfessorId = professorId;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setFilterStatus(DefenseStatus? status) {
    _filterStatus = status;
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
    _filterDate = null;
    _filterRoomId = null;
    _filterStudentId = null;
    _filterProfessorId = null;
    _filterStatus = null;
    _searchQuery = null;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  // Méthodes utilitaires
  Defense? getDefenseById(String id) {
    try {
      return _defenses.firstWhere((defense) => defense.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Defense> getDefensesByDate(DateTime date) {
    return _defenses.where((defense) {
      return defense.scheduledDate.year == date.year &&
             defense.scheduledDate.month == date.month &&
             defense.scheduledDate.day == date.day;
    }).toList();
  }

  List<Defense> getDefensesByRoom(String roomId) {
    return _defenses.where((defense) => defense.roomId == roomId).toList();
  }

  List<Defense> getDefensesByStudent(String studentId) {
    return _defenses.where((defense) => defense.studentId == studentId).toList();
  }

  List<Defense> getDefensesByProfessor(String professorId) {
    return _defenses.where((defense) {
      return defense.juryIds?.contains(professorId) == true ||
             defense.juryPresidentId == professorId;
    }).toList();
  }

  List<Defense> searchDefenses(String query) {
    if (query.isEmpty) return _defenses;
    
    final lowercaseQuery = query.toLowerCase();
    return _defenses.where((defense) {
      return defense.thesisTitle.toLowerCase().contains(lowercaseQuery) ||
             defense.id.toLowerCase().contains(lowercaseQuery) ||
             (defense.remarks?.toLowerCase().contains(lowercaseQuery) ?? false);
    }).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Statistiques
  Map<String, dynamic> getStats() {
    final now = DateTime.now();
    
    final upcoming = _defenses.where((d) => d.scheduledDate.isAfter(now)).length;
    final past = _defenses.where((d) => d.scheduledDate.isBefore(now)).length;
    final today = _defenses.where((d) => d.isToday).length;
    
    final byStatus = <DefenseStatus, int>{};
    for (final defense in _defenses) {
      byStatus[defense.status] = (byStatus[defense.status] ?? 0) + 1;
    }
    
    return {
      'total': _defenses.length,
      'upcoming': upcoming,
      'past': past,
      'today': today,
      'byStatus': byStatus,
    };
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('defensesCount', _defenses.length));
    properties.add(DiagnosticsProperty<bool>('isLoading', _isLoading));
    properties.add(DiagnosticsProperty<bool>('hasMore', _hasMore));
    properties.add(StringProperty('error', _error));
    properties.add(IntProperty('currentPage', _currentPage));
    properties.add(StringProperty('filterDate', _filterDate?.toString()));
    properties.add(StringProperty('searchQuery', _searchQuery));
  }
}