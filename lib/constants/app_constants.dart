// lib/constants/app_constants.dart

/// Constantes globales de l'application
class AppConstants {
  // Informations sur l'application
  static const String appName = 'DefenseFlow';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  static const String appPackageName = 'com.defenseflow.app';
  static const String appDescription = 'Système de gestion des soutenances universitaires';
  static const String appCompany = 'ENEAM';
  static const String appSupportEmail = 'support@defenseflow.bj';
  static const String appWebsite = 'https://defenseflow.bj';
  
  // Configuration API
  static const String baseUrl = 'http://localhost:3000/api';
  static const String apiVersion = 'v1';
  static const bool useMockData = false; // Utiliser des données mock pour le développement
  
  // Gestion des fichiers
  static const int maxFileSizeMB = 10;
  static const int maxFileSizeBytes = maxFileSizeMB * 1024 * 1024;
  static const List<String> allowedFileTypes = [
    'pdf',
    'doc',
    'docx',
    'ppt',
    'pptx',
    'jpg',
    'jpeg',
    'png'
  ];
  static const String defaultFileStoragePath = 'defenseflow_documents';
  
  // Pagination
  static const int itemsPerPage = 20;
  static const int itemsPerPageSmall = 10;
  static const int itemsPerPageLarge = 50;
  
  // Timeouts
  static const int timeoutSeconds = 30;
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration cacheTimeout = Duration(minutes: 15);
  static const Duration debounceDelay = Duration(milliseconds: 500);
  static const Duration refreshInterval = Duration(minutes: 5);
  
  // Formats date/heure
  static const String defaultDateFormat = 'dd/MM/yyyy';
  static const String defaultTimeFormat = 'HH:mm';
  static const String defaultDateTimeFormat = '$defaultDateFormat $defaultTimeFormat';
  static const String apiDateFormat = 'yyyy-MM-dd';
  static const String apiDateTimeFormat = "yyyy-MM-dd'T'HH:mm:ss'Z'";
  static const String displayDateFormat = 'EEE, d MMM yyyy';
  static const String displayTimeFormat = 'HH:mm:ss';
  static const String displayDateTimeFormat = '$displayDateFormat à $displayTimeFormat';
  
  // Clés de stockage
  static const String authTokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  static const String themeModeKey = 'theme_mode';
  static const String languageKey = 'language';
  static const String firstLaunchKey = 'first_launch';
  static const String lastSyncKey = 'last_sync';
  
  // Paramètres de débogage
  static const bool debugLogging = true;
  static const bool isDevelopment = true;
  static const bool enablePerformanceOverlay = false;
  static const bool enableSlowAnimations = false;
  static const bool showDebugBanner = true;
  
  // Constantes UI
  static const double appBarElevation = 4.0;
  static const double cardElevation = 2.0;
  static const double cardRadius = 12.0;
  static const double chipRadius = 20.0;
  static const double chipPadding = 8.0;
  static const double buttonRadius = 8.0;
  static const double inputRadius = 8.0;
  static const double dialogRadius = 16.0;
  static const double snackbarRadius = 8.0;
  static const double fabRadius = 28.0;
  
  // Tailles d'icônes
  static const double iconSizeXXS = 12.0;
  static const double iconSizeXS = 16.0;
  static const double iconSizeS = 20.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXL = 48.0;
  static const double iconSizeXXL = 64.0;
  
  // Espacement
  static const double spacingXXS = 2.0;
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;
  static const double spacingXXXL = 64.0;
  
  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;
  static const int minTitleLength = 5;
  static const int maxTitleLength = 200;
  static const int minDescriptionLength = 10;
  static const int maxDescriptionLength = 1000;
  static const int maxEmailLength = 255;
  static const int maxPhoneLength = 20;
  static const int maxAddressLength = 500;
  static const int maxNoteLength = 2000;
  
  // Configuration académique
  static const double minGrade = 0.0;
  static const double maxGrade = 20.0;
  static const double passingGrade = 10.0;
  static const double goodGrade = 12.0;
  static const double veryGoodGrade = 14.0;
  static const double excellentGrade = 16.0;
  
  static const List<String> academicLevels = [
    'Licence 1',
    'Licence 2',
    'Licence 3',
    'Master 1',
    'Master 2',
    'Doctorat'
  ];
  
  static const List<String> programs = [
    'Informatique',
    'Gestion',
    'Finance',
    'Marketing',
    'Comptabilité',
    'Ressources Humaines',
    'Droit',
    'Communication'
  ];
  
  static const List<String> defenseTypes = [
    'Licence',
    'Master',
    'Doctorat',
    'Soutenance intermédiaire',
    'Soutenance finale'
  ];
  
  static const List<String> buildingNames = [
    'Bâtiment A',
    'Bâtiment B',
    'Bâtiment C',
    'Bâtiment D',
    'Amphithéâtre Principal',
    'Bibliothèque'
  ];
  
  // Configuration locale
  static const String defaultLocale = 'fr_BJ';
  static const String defaultLanguage = 'fr';
  static const String currency = 'FCFA';
  static const String currencySymbol = 'F';
  static const String timezone = 'Africa/Porto-Novo';
  
  // Rôles utilisateurs
  static const String roleAdmin = 'admin';
  static const String roleProfessor = 'professor';
  static const String roleStudent = 'student';
  static const String roleCoordinator = 'coordinator';
  static const String roleSecretary = 'secretary';
  
  // Statuts
  static const String statusActive = 'active';
  static const String statusInactive = 'inactive';
  static const String statusPending = 'pending';
  static const String statusApproved = 'approved';
  static const String statusRejected = 'rejected';
  static const String statusScheduled = 'scheduled';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';
  static const String statusDelayed = 'delayed';
  
  // Chemins d'accès
  static const String documentsPath = '/documents';
  static const String uploadsPath = '/uploads';
  static const String exportsPath = '/exports';
  static const String backupsPath = '/backups';
  
  // URL externes
  static const String privacyPolicyUrl = 'https://defenseflow.bj/privacy';
  static const String termsOfServiceUrl = 'https://defenseflow.bj/terms';
  static const String helpCenterUrl = 'https://help.defenseflow.bj';
  static const String apiDocumentationUrl = 'https://api.defenseflow.bj/docs';
  
  // Versions minimales
  static const String minAndroidVersion = '8.0';
  static const String minIOSVersion = '13.0';
  
  // Méthodes helper
  static String getFullApiUrl(String endpoint) => '$baseUrl/$apiVersion$endpoint';
  
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
  
  static Duration getSyncFrequency(String frequency) {
    switch (frequency) {
      case 'never':
        return Duration(days: 365);
      case 'hourly':
        return Duration(hours: 1);
      case 'every_6_hours':
        return Duration(hours: 6);
      case 'daily':
        return Duration(days: 1);
      case 'weekly':
        return Duration(days: 7);
      default:
        return Duration(hours: 6);
    }
  }
}