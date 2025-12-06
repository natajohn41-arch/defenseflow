import 'package:flutter/foundation.dart';
import '../models/student.dart';
import '../services/api/student_service.dart';

class StudentProvider with ChangeNotifier, DiagnosticableTreeMixin {
  final StudentService _studentService = StudentService();
  
  List<Student> _students = [];
  Map<String, List<Student>> _studentsByProgram = {};
  Map<String, List<Student>> _studentsByLevel = {};
  Map<int, List<Student>> _studentsByPromotion = {};
  
  bool _isLoading = false;
  bool _isLoadingStats = false;
  
  String? _error;
  int _currentPage = 1;
  int _pageSize = 20;
  bool _hasMore = true;
  
  // Filtres
  String? _filterProgram;
  StudentLevel? _filterLevel;
  int? _filterPromotionYear;
  String? _filterSupervisorId;
  bool? _filterHasThesis;
  bool? _filterIsActive;
  String? _searchQuery;
  
  List<Student> get students => _students;
  Map<String, List<Student>> get studentsByProgram => _studentsByProgram;
  Map<String, List<Student>> get studentsByLevel => _studentsByLevel;
  Map<int, List<Student>> get studentsByPromotion => _studentsByPromotion;
  
  bool get isLoading => _isLoading;
  bool get isLoadingStats => _isLoadingStats;
  
  String? get error => _error;
  bool get hasMore => _hasMore;
  
  // Getters pour les filtres
  String? get filterProgram => _filterProgram;
  StudentLevel? get filterLevel => _filterLevel;
  int? get filterPromotionYear => _filterPromotionYear;
  String? get filterSupervisorId => _filterSupervisorId;
  bool? get filterHasThesis => _filterHasThesis;
  bool? get filterIsActive => _filterIsActive;
  String? get searchQuery => _searchQuery;

  // Chargement avec pagination
  Future<void> loadStudents({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _students = [];
      _hasMore = true;
    }
    
    if (!_hasMore && !refresh) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final newStudents = await _studentService.getStudents(
        page: _currentPage,
        pageSize: _pageSize,
        program: _filterProgram,
        level: _filterLevel,
        promotionYear: _filterPromotionYear,
        supervisorId: _filterSupervisorId,
        hasThesis: _filterHasThesis,
        isActive: _filterIsActive,
        searchQuery: _searchQuery,
      );
      
      if (newStudents.isEmpty) {
        _hasMore = false;
      } else {
        if (refresh) {
          _students = newStudents;
        } else {
          _students.addAll(newStudents);
        }
        _currentPage++;
        
        // Mettre à jour les sous-listes
        _updateGroupedLists();
      }
    } catch (e) {
      _error = 'Erreur lors du chargement des étudiants: $e';
      if (kDebugMode) {
        print('StudentProvider loadStudents error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mise à jour des listes groupées
  void _updateGroupedLists() {
    _studentsByProgram.clear();
    _studentsByLevel.clear();
    _studentsByPromotion.clear();
    
    for (final student in _students) {
      // Grouper par programme
      if (student.program != null) {
        _studentsByProgram.putIfAbsent(student.program!, () => []).add(student);
      }
      
      // Grouper par niveau
      if (student.level != null) {
        final levelKey = student.level!.displayName;
        _studentsByLevel.putIfAbsent(levelKey, () => []).add(student);
      }
      
      // Grouper par promotion
      if (student.promotionYear != null) {
        _studentsByPromotion.putIfAbsent(student.promotionYear!, () => []).add(student);
      }
    }
  }

  // Chargement des statistiques
  Future<Map<String, dynamic>> loadStatistics() async {
    _isLoadingStats = true;
    _error = null;
    notifyListeners();
    
    try {
      final stats = await _studentService.getStatistics();
      _isLoadingStats = false;
      notifyListeners();
      return stats;
    } catch (e) {
      _error = 'Erreur lors du chargement des statistiques: $e';
      _isLoadingStats = false;
      notifyListeners();
      return {};
    }
  }

  // CRUD Operations
  Future<Student?> addStudent(Student student) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final createdStudent = await _studentService.createStudent(student);
      if (createdStudent != null) {
        _students.insert(0, createdStudent);
        _updateGroupedLists();
        notifyListeners();
      }
      return createdStudent;
    } catch (e) {
      _error = 'Erreur lors de l\'ajout: $e';
      if (kDebugMode) {
        print('StudentProvider addStudent error: $e');
      }
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Student?> updateStudent(Student student) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final updatedStudent = await _studentService.updateStudent(student.id, student);
      if (updatedStudent != null) {
        final index = _students.indexWhere((s) => s.id == student.id);
        if (index != -1) {
          _students[index] = updatedStudent;
          _updateGroupedLists();
          notifyListeners();
        }
      }
      return updatedStudent;
    } catch (e) {
      _error = 'Erreur lors de la modification: $e';
      if (kDebugMode) {
        print('StudentProvider updateStudent error: $e');
      }
      return null;
    } finally {
      _isLoading = false;
    }
  }

  Future<bool> deleteStudent(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final success = await _studentService.deleteStudent(id);
      if (success) {
        _students.removeWhere((student) => student.id == id);
        _updateGroupedLists();
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Erreur lors de la suppression: $e';
      if (kDebugMode) {
        print('StudentProvider deleteStudent error: $e');
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Recherche et filtres
  void setFilterProgram(String? program) {
    _filterProgram = program;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setFilterLevel(StudentLevel? level) {
    _filterLevel = level;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setFilterPromotionYear(int? year) {
    _filterPromotionYear = year;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setFilterSupervisorId(String? supervisorId) {
    _filterSupervisorId = supervisorId;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setFilterHasThesis(bool? hasThesis) {
    _filterHasThesis = hasThesis;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  void setFilterIsActive(bool? isActive) {
    _filterIsActive = isActive;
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
    _filterProgram = null;
    _filterLevel = null;
    _filterPromotionYear = null;
    _filterSupervisorId = null;
    _filterHasThesis = null;
    _filterIsActive = null;
    _searchQuery = null;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  // Méthodes utilitaires
  Student? getStudentById(String id) {
    try {
      return _students.firstWhere((student) => student.id == id);
    } catch (e) {
      return null;
    }
  }

  Student? getStudentByEmail(String email) {
    try {
      return _students.firstWhere((student) => student.email == email);
    } catch (e) {
      return null;
    }
  }

  Student? getStudentByStudentNumber(String studentNumber) {
    try {
      return _students.firstWhere((student) => student.studentNumber == studentNumber);
    } catch (e) {
      return null;
    }
  }

  List<Student> getStudentsByProgram(String program) {
    return _studentsByProgram[program] ?? [];
  }

  List<Student> getStudentsByLevel(StudentLevel level) {
    final levelKey = level.displayName;
    return _studentsByLevel[levelKey] ?? [];
  }

  List<Student> getStudentsByPromotion(int year) {
    return _studentsByPromotion[year] ?? [];
  }

  List<Student> getStudentsBySupervisor(String supervisorId) {
    return _students.where((student) => student.supervisorId == supervisorId).toList();
  }

  List<Student> getStudentsWithoutThesis() {
    return _students.where((student) => !student.hasThesis).toList();
  }

  List<Student> getActiveStudents() {
    return _students.where((student) => student.isActive).toList();
  }

  List<Student> searchStudents(String query) {
    if (query.isEmpty) return _students;
    
    final lowercaseQuery = query.toLowerCase();
    return _students.where((student) {
      return student.fullName.toLowerCase().contains(lowercaseQuery) ||
             student.email.toLowerCase().contains(lowercaseQuery) ||
             (student.studentNumber?.toLowerCase().contains(lowercaseQuery) ?? false) ||
             (student.program?.toLowerCase().contains(lowercaseQuery) ?? false);
    }).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Méthode pour charger des données de test (développement seulement)
  Future<void> loadMockData() async {
    if (!kDebugMode) return;
    
    _isLoading = true;
    notifyListeners();
    
    await Future.delayed(const Duration(seconds: 1));
    
    _students = [
      Student(
        id: '1',
        firstName: 'Jean',
        lastName: 'Dupont',
        email: 'jean.dupont@eneam.bj',
        studentNumber: 'ETU001',
        phone: '+229 01 02 03 04',
        program: 'Informatique',
        level: StudentLevel.bachelor3,
        promotionYear: 2024,
        averageGrade: 15.5,
        profilePictureUrl: null,
        supervisorId: 'PROF001',
        isActive: true,
      ),
      Student(
        id: '2',
        firstName: 'Marie',
        lastName: 'Martin',
        email: 'marie.martin@eneam.bj',
        studentNumber: 'ETU002',
        phone: '+229 05 06 07 08',
        program: 'Gestion',
        level: StudentLevel.master1,
        promotionYear: 2024,
        averageGrade: 16.2,
        profilePictureUrl: null,
        supervisorId: 'PROF002',
        isActive: true,
      ),
      Student(
        id: '3',
        firstName: 'Paul',
        lastName: 'Lambert',
        email: 'paul.lambert@eneam.bj',
        studentNumber: 'ETU003',
        phone: '+229 09 10 11 12',
        program: 'Finance',
        level: StudentLevel.bachelor2,
        promotionYear: 2025,
        averageGrade: 14.8,
        profilePictureUrl: null,
        supervisorId: null,
        isActive: true,
      ),
      Student(
        id: '4',
        firstName: 'Sophie',
        lastName: 'Bernard',
        email: 'sophie.bernard@eneam.bj',
        studentNumber: 'ETU004',
        phone: '+229 13 14 15 16',
        program: 'Informatique',
        level: StudentLevel.master2,
        promotionYear: 2023,
        averageGrade: 17.5,
        profilePictureUrl: null,
        supervisorId: 'PROF001',
        isActive: false,
      ),
      Student(
        id: '5',
        firstName: 'Thomas',
        lastName: 'Petit',
        email: 'thomas.petit@eneam.bj',
        studentNumber: 'ETU005',
        phone: '+229 17 18 19 20',
        program: 'Gestion',
        level: StudentLevel.bachelor3,
        promotionYear: 2024,
        averageGrade: 13.2,
        profilePictureUrl: null,
        supervisorId: 'PROF003',
        isActive: true,
      ),
    ];
    
    _updateGroupedLists();
    _isLoading = false;
    notifyListeners();
  }

  void clearStudents() {
    _students = [];
    _studentsByProgram.clear();
    _studentsByLevel.clear();
    _studentsByPromotion.clear();
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }

  // Statistiques locales
  Map<String, dynamic> getLocalStats() {
    final total = _students.length;
    final active = _students.where((s) => s.isActive).length;
    final inactive = total - active;
    final withThesis = _students.where((s) => s.hasThesis).length;
    final withoutThesis = total - withThesis;
    
    final byProgram = <String, int>{};
    final byLevel = <String, int>{};
    final byPromotion = <int, int>{};
    
    double totalGrade = 0;
    int gradedCount = 0;
    
    for (final student in _students) {
      // Statistiques par programme
      if (student.program != null) {
        byProgram[student.program!] = (byProgram[student.program!] ?? 0) + 1;
      }
      
      // Statistiques par niveau
      if (student.level != null) {
        final levelName = student.level!.displayName;
        byLevel[levelName] = (byLevel[levelName] ?? 0) + 1;
      }
      
      // Statistiques par promotion
      if (student.promotionYear != null) {
        byPromotion[student.promotionYear!] = (byPromotion[student.promotionYear!] ?? 0) + 1;
      }
      
      // Calcul moyenne générale
      if (student.averageGrade != null) {
        totalGrade += student.averageGrade!;
        gradedCount++;
      }
    }
    
    final averageGrade = gradedCount > 0 ? (totalGrade / gradedCount) : 0;
    
    return {
      'total': total,
      'active': active,
      'inactive': inactive,
      'withThesis': withThesis,
      'withoutThesis': withoutThesis,
      'averageGrade': averageGrade,
      'byProgram': byProgram,
      'byLevel': byLevel,
      'byPromotion': byPromotion,
    };
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('studentsCount', _students.length));
    properties.add(DiagnosticsProperty<bool>('isLoading', _isLoading));
    properties.add(DiagnosticsProperty<bool>('hasMore', _hasMore));
    properties.add(StringProperty('error', _error));
    properties.add(IntProperty('currentPage', _currentPage));
    properties.add(StringProperty('filterProgram', _filterProgram));
    properties.add(EnumProperty('filterLevel', _filterLevel));
    properties.add(IntProperty('filterPromotionYear', _filterPromotionYear));
  }
}