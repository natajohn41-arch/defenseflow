// lib/constants/api_constants.dart

/// Constantes relatives à l'API et aux points d'accès
class ApiConstants {
  // Base URL
  static const String baseUrl = 'http://localhost:3000/api';
  
  // Endpoints d'authentification
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String me = '/auth/me';
  
  // Endpoints étudiants
  static const String students = '/students';
  static const String studentDetail = '/students/';
  static const String studentsSearch = '/students/search';
  static const String studentsWithTheses = '/students/with-theses';
  static const String studentsWithoutDefense = '/students/without-defense';
  static const String studentsBySupervisor = '/students/supervisor/';
  
  // Endpoints professeurs
  static const String professors = '/professors';
  static const String professorDetail = '/professors/';
  static const String professorsSearch = '/professors/search';
  static const String professorsByDepartment = '/professors/department/';
  
  // Endpoints soutenances
  static const String defenses = '/defenses';
  static const String defenseDetail = '/defenses/';
  static const String defensesSearch = '/defenses/search';
  static const String defensesByDate = '/defenses/date/';
  static const String defensesByStudent = '/defenses/student/';
  static const String defensesByJury = '/defenses/jury/';
  static const String defenseStatus = '/defenses/status';
  static const String defenseJury = '/defenses/jury';
  static const String defenseFiles = '/defenses/files';
  
  // Endpoints salles
  static const String rooms = '/rooms';
  static const String roomDetail = '/rooms/';
  static const String roomsSearch = '/rooms/search';
  static const String roomsAvailable = '/rooms/available';
  static const String roomsByBuilding = '/rooms/building/';
  static const String roomsByEquipment = '/rooms/equipment/';
  static const String roomAvailability = '/rooms/availability';
  static const String roomPhoto = '/rooms/photo';
  
  // Endpoints thèses/mémoires
  static const String theses = '/theses';
  static const String thesisDetail = '/theses/';
  static const String thesesSearch = '/theses/search';
  static const String thesisUpload = '/theses/upload';
  static const String thesisValidate = '/theses/validate';
  static const String thesisDownload = '/theses/download';
  
  // Endpoints évaluations
  static const String evaluations = '/evaluations';
  static const String evaluationDetail = '/evaluations/';
  static const String evaluationsByDefense = '/evaluations/defense/';
  static const String evaluationSubmit = '/evaluations/submit';
  
  // Endpoints utilisateurs
  static const String users = '/users';
  static const String userDetail = '/users/';
  static const String userProfile = '/users/profile';
  static const String userProfilePicture = '/users/profile-picture';
  static const String userPassword = '/users/password';
  
  // Endpoints statistiques
  static const String stats = '/stats';
  static const String statsOverview = '/stats/overview';
  static const String statsDefenses = '/stats/defenses';
  static const String statsStudents = '/stats/students';
  static const String statsRooms = '/stats/rooms';
  
  // Endpoints exports
  static const String export = '/export';
  static const String exportDefenses = '/export/defenses';
  static const String exportStudents = '/export/students';
  static const String exportGrades = '/export/grades';
  
  // Endpoints système
  static const String health = '/health';
  static const String version = '/version';
  static const String logs = '/logs';
  
  // Configuration des timeouts
  static const int connectTimeout = 30000; // 30 secondes
  static const int receiveTimeout = 30000; // 30 secondes
  static const int sendTimeout = 30000; // 30 secondes
  
  // Configuration des headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Accept-Language': 'fr',
  };
  
  // Codes de statut personnalisés
  static const int successCode = 200;
  static const int createdCode = 201;
  static const int noContentCode = 204;
  static const int badRequestCode = 400;
  static const int unauthorizedCode = 401;
  static const int forbiddenCode = 403;
  static const int notFoundCode = 404;
  static const int conflictCode = 409;
  static const int serverErrorCode = 500;
  
  // Codes d'erreur personnalisés de l'API
  static const String invalidCredentials = 'INVALID_CREDENTIALS';
  static const String tokenExpired = 'TOKEN_EXPIRED';
  static const String tokenInvalid = 'TOKEN_INVALID';
  static const String userNotFound = 'USER_NOT_FOUND';
  static const String emailExists = 'EMAIL_EXISTS';
  static const String studentNumberExists = 'STUDENT_NUMBER_EXISTS';
  static const String roomUnavailable = 'ROOM_UNAVAILABLE';
  static const String defenseConflict = 'DEFENSE_CONFLICT';
  static const String fileTooLarge = 'FILE_TOO_LARGE';
  static const String invalidFileType = 'INVALID_FILE_TYPE';
  
  // Méthodes helper
  static String getStudentDetailUrl(String id) => '$students/$id';
  static String getProfessorDetailUrl(String id) => '$professors/$id';
  static String getDefenseDetailUrl(String id) => '$defenses/$id';
  static String getRoomDetailUrl(String id) => '$rooms/$id';
  static String getThesisDetailUrl(String id) => '$theses/$id';
  static String getEvaluationDetailUrl(String id) => '$evaluations/$id';
  static String getUserDetailUrl(String id) => '$users/$id';
  
  static String getDefensesByDateUrl(DateTime date) {
    final formattedDate = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return '$defensesByDate$formattedDate';
  }
  
  static String getDefensesByStudentUrl(String studentId) => '$defensesByStudent$studentId';
  static String getDefensesByJuryUrl(String professorId) => '$defensesByJury$professorId';
  static String getStudentsBySupervisorUrl(String professorId) => '$studentsBySupervisor$professorId';
  static String getRoomsByBuildingUrl(String building) => '$roomsByBuilding$building';
  static String getRoomsByEquipmentUrl(String equipment) => '$roomsByEquipment$equipment';
  static String getEvaluationsByDefenseUrl(String defenseId) => '$evaluationsByDefense$defenseId';
}