// lib/constants/route_names.dart

/// Noms et chemins des routes de l'application
class RouteNames {
  // Routes d'authentification
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String verifyEmail = '/verify-email';
  
  // Routes principales
  static const String home = '/home';
  static const String dashboard = '/dashboard';
  static const String main = '/main';
  
  // Routes étudiant
  static const String studentList = '/students';
  static const String studentDetail = '/students/detail';
  static const String addStudent = '/students/add';
  static const String editStudent = '/students/edit';
  static const String studentThesis = '/students/thesis';
  static const String studentDefenses = '/students/defenses';
  static const String studentGrades = '/students/grades';
  static const String studentProfile = '/students/profile';
  
  // Routes professeur
  static const String professorList = '/professors';
  static const String professorDetail = '/professors/detail';
  static const String addProfessor = '/professors/add';
  static const String editProfessor = '/professors/edit';
  static const String professorSupervisions = '/professors/supervisions';
  static const String professorJury = '/professors/jury';
  static const String professorSchedule = '/professors/schedule';
  static const String professorProfile = '/professors/profile';
  
  // Routes soutenances
  static const String defenseList = '/defenses';
  static const String defenseCalendar = '/defenses/calendar';
  static const String defenseDetail = '/defenses/detail';
  static const String addDefense = '/defenses/add';
  static const String editDefense = '/defenses/edit';
  static const String juryAssignment = '/defenses/jury';
  static const String defenseEvaluation = '/defenses/evaluation';
  static const String defenseDocuments = '/defenses/documents';
  static const String defenseReport = '/defenses/report';
  
  // Routes salles
  static const String roomList = '/rooms';
  static const String roomDetail = '/rooms/detail';
  static const String addRoom = '/rooms/add';
  static const String editRoom = '/rooms/edit';
  static const String roomCalendar = '/rooms/calendar';
  static const String roomBooking = '/rooms/booking';
  static const String roomAvailability = '/rooms/availability';
  
  // Routes thèses/mémoires
  static const String thesisList = '/theses';
  static const String thesisDetail = '/theses/detail';
  static const String addThesis = '/theses/add';
  static const String editThesis = '/theses/edit';
  static const String thesisUpload = '/theses/upload';
  static const String thesisReview = '/theses/review';
  static const String thesisValidation = '/theses/validation';
  
  // Routes évaluations
  static const String evaluationList = '/evaluations';
  static const String evaluationDetail = '/evaluations/detail';
  static const String addEvaluation = '/evaluations/add';
  static const String editEvaluation = '/evaluations/edit';
  static const String evaluationReport = '/evaluations/report';
  
  // Routes statistiques
  static const String statsOverview = '/stats/overview';
  static const String statsDefenses = '/stats/defenses';
  static const String statsStudents = '/stats/students';
  static const String statsGrades = '/stats/grades';
  static const String statsRooms = '/stats/rooms';
  
  // Routes paramètres
  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String accountSettings = '/settings/account';
  static const String notificationSettings = '/settings/notifications';
  static const String privacySettings = '/settings/privacy';
  static const String languageSettings = '/settings/language';
  static const String themeSettings = '/settings/theme';
  static const String about = '/settings/about';
  static const String help = '/settings/help';
  static const String feedback = '/settings/feedback';
  
  // Routes administration
  static const String adminDashboard = '/admin/dashboard';
  static const String userManagement = '/admin/users';
  static const String systemSettings = '/admin/settings';
  static const String auditLogs = '/admin/logs';
  static const String backupRestore = '/admin/backup';
  static const String dataExport = '/admin/export';
  
  // Routes utilitaires
  static const String fileBrowser = '/files/browser';
  static const String fileUpload = '/files/upload';
  static const String documentViewer = '/documents/viewer';
  static const String calendarView = '/calendar';
  static const String searchResults = '/search';
  static const String offlineMode = '/offline';
  
  // Paramètres de route
  static const String paramId = 'id';
  static const String paramStudentId = 'studentId';
  static const String paramProfessorId = 'professorId';
  static const String paramDefenseId = 'defenseId';
  static const String paramRoomId = 'roomId';
  static const String paramThesisId = 'thesisId';
  static const String paramEvaluationId = 'evaluationId';
  static const String paramUserId = 'userId';
  static const String paramDate = 'date';
  static const String paramType = 'type';
  static const String paramQuery = 'query';
  static const String paramTab = 'tab';
  
  // Méthodes helper pour générer les chemins avec paramètres
  static String getStudentDetailPath(String id) => '$studentDetail?id=$id';
  static String getEditStudentPath(String id) => '$editStudent?id=$id';
  static String getStudentThesisPath(String studentId) => '$studentThesis?studentId=$studentId';
  static String getStudentDefensesPath(String studentId) => '$studentDefenses?studentId=$studentId';
  
  static String getProfessorDetailPath(String id) => '$professorDetail?id=$id';
  static String getEditProfessorPath(String id) => '$editProfessor?id=$id';
  static String getProfessorSupervisionsPath(String professorId) => '$professorSupervisions?professorId=$professorId';
  static String getProfessorJuryPath(String professorId) => '$professorJury?professorId=$professorId';
  
  static String getDefenseDetailPath(String id) => '$defenseDetail?id=$id';
  static String getEditDefensePath(String id) => '$editDefense?id=$id';
  static String getJuryAssignmentPath(String defenseId) => '$juryAssignment?defenseId=$defenseId';
  static String getDefenseEvaluationPath(String defenseId) => '$defenseEvaluation?defenseId=$defenseId';
  static String getDefenseDocumentsPath(String defenseId) => '$defenseDocuments?defenseId=$defenseId';
  
  static String getRoomDetailPath(String id) => '$roomDetail?id=$id';
  static String getEditRoomPath(String id) => '$editRoom?id=$id';
  static String getRoomCalendarPath(String roomId) => '$roomCalendar?roomId=$roomId';
  static String getRoomAvailabilityPath(String roomId) => '$roomAvailability?roomId=$roomId';
  
  static String getThesisDetailPath(String id) => '$thesisDetail?id=$id';
  static String getEditThesisPath(String id) => '$editThesis?id=$id';
  static String getThesisUploadPath(String thesisId) => '$thesisUpload?thesisId=$thesisId';
  
  static String getEvaluationDetailPath(String id) => '$evaluationDetail?id=$id';
  static String getEditEvaluationPath(String id) => '$editEvaluation?id=$id';
  
  static String getSearchResultsPath(String query, String type) => '$searchResults?query=$query&type=$type';
  static String getCalendarViewPath(DateTime date) => '$calendarView?date=${date.toIso8601String()}';
  
  // Groupes de routes
  static const List<String> authRoutes = [
    splash,
    login,
    register,
    forgotPassword,
    resetPassword,
    verifyEmail,
  ];
  
  static const List<String> mainRoutes = [
    home,
    dashboard,
    studentList,
    professorList,
    defenseList,
    defenseCalendar,
    roomList,
    thesisList,
    evaluationList,
    settings,
    profile,
  ];
  
  static const List<String> studentRoutes = [
    studentDetail,
    addStudent,
    editStudent,
    studentThesis,
    studentDefenses,
    studentGrades,
    studentProfile,
  ];
  
  static const List<String> professorRoutes = [
    professorDetail,
    addProfessor,
    editProfessor,
    professorSupervisions,
    professorJury,
    professorSchedule,
    professorProfile,
  ];
  
  static const List<String> adminRoutes = [
    adminDashboard,
    userManagement,
    systemSettings,
    auditLogs,
    backupRestore,
    dataExport,
  ];
  
  // Méthodes de vérification
  static bool isAuthRoute(String route) => authRoutes.contains(route);
  static bool isMainRoute(String route) => mainRoutes.contains(route);
  static bool isStudentRoute(String route) => studentRoutes.contains(route);
  static bool isProfessorRoute(String route) => professorRoutes.contains(route);
  static bool isAdminRoute(String route) => adminRoutes.contains(route);
  
  // Extrait les paramètres d'une route
  static Map<String, String> extractParams(String route) {
    final params = <String, String>{};
    final uri = Uri.parse(route);
    
    uri.queryParameters.forEach((key, value) {
      params[key] = value;
    });
    
    return params;
  }
}