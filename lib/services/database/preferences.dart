// lib/services/database/preferences.dart
import 'package:shared_preferences/shared_preferences.dart';

class Preferences {
  static late SharedPreferences _prefs;
  static bool _initialized = false;
  
  // Keys
  static const String _keyAuthToken = 'auth_token';
  static const String _keyUserData = 'user_data';
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyLanguage = 'language';
  static const String _keyNotifications = 'notifications';
  static const String _keyDefenseReminders = 'defense_reminders';
  static const String _keyLastSync = 'last_sync';
  static const String _keyDefaultView = 'default_view';
  static const String _keyShowCompleted = 'show_completed';
  static const String _keyFirstLaunch = 'first_launch';
  static const String _keyLastAppVersion = 'last_app_version';
  static const String _keyBiometricAuth = 'biometric_auth';
  static const String _keyAutoSync = 'auto_sync';
  static const String _keySyncFrequency = 'sync_frequency';
  static const String _keyDataUsage = 'data_usage';
  static const String _keyOfflineMode = 'offline_mode';
  static const String _keySelectedProgram = 'selected_program';
  static const String _keySelectedBuilding = 'selected_building';
  
  static Future<void> init() async {
    if (_initialized) return;
    
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }
  
  static void _checkInitialized() {
    if (!_initialized) {
      throw Exception('Preferences not initialized. Call Preferences.init() first.');
    }
  }
  
  // Auth
  static String? get authToken {
    _checkInitialized();
    return _prefs.getString(_keyAuthToken);
  }
  
  static set authToken(String? value) {
    _checkInitialized();
    if (value == null) {
      _prefs.remove(_keyAuthToken);
    } else {
      _prefs.setString(_keyAuthToken, value);
    }
  }
  
  static String? get userData {
    _checkInitialized();
    return _prefs.getString(_keyUserData);
  }
  
  static set userData(String? value) {
    _checkInitialized();
    if (value == null) {
      _prefs.remove(_keyUserData);
    } else {
      _prefs.setString(_keyUserData, value);
    }
  }
  
  // Theme
  static bool get isDarkMode {
    _checkInitialized();
    return _prefs.getBool(_keyDarkMode) ?? false;
  }
  
  static set isDarkMode(bool value) {
    _checkInitialized();
    _prefs.setBool(_keyDarkMode, value);
  }
  
  // Language
  static String get language {
    _checkInitialized();
    return _prefs.getString(_keyLanguage) ?? 'fr';
  }
  
  static set language(String value) {
    _checkInitialized();
    _prefs.setString(_keyLanguage, value);
  }
  
  // Notifications
  static bool get notificationsEnabled {
    _checkInitialized();
    return _prefs.getBool(_keyNotifications) ?? true;
  }
  
  static set notificationsEnabled(bool value) {
    _checkInitialized();
    _prefs.setBool(_keyNotifications, value);
  }
  
  static bool get defenseReminders {
    _checkInitialized();
    return _prefs.getBool(_keyDefenseReminders) ?? true;
  }
  
  static set defenseReminders(bool value) {
    _checkInitialized();
    _prefs.setBool(_keyDefenseReminders, value);
  }
  
  // Cache & Sync
  static int get lastSyncTime {
    _checkInitialized();
    return _prefs.getInt(_keyLastSync) ?? 0;
  }
  
  static set lastSyncTime(int value) {
    _checkInitialized();
    _prefs.setInt(_keyLastSync, value);
  }
  
  // User preferences
  static String get defaultView {
    _checkInitialized();
    return _prefs.getString(_keyDefaultView) ?? 'calendar';
  }
  
  static set defaultView(String value) {
    _checkInitialized();
    _prefs.setString(_keyDefaultView, value);
  }
  
  static bool get showCompletedDefenses {
    _checkInitialized();
    return _prefs.getBool(_keyShowCompleted) ?? true;
  }
  
  static set showCompletedDefenses(bool value) {
    _checkInitialized();
    _prefs.setBool(_keyShowCompleted, value);
  }
  
  // App state
  static bool get isFirstLaunch {
    _checkInitialized();
    return _prefs.getBool(_keyFirstLaunch) ?? true;
  }
  
  static set isFirstLaunch(bool value) {
    _checkInitialized();
    _prefs.setBool(_keyFirstLaunch, value);
  }
  
  static String? get lastAppVersion {
    _checkInitialized();
    return _prefs.getString(_keyLastAppVersion);
  }
  
  static set lastAppVersion(String? value) {
    _checkInitialized();
    if (value == null) {
      _prefs.remove(_keyLastAppVersion);
    } else {
      _prefs.setString(_keyLastAppVersion, value);
    }
  }
  
  // Security
  static bool get biometricAuth {
    _checkInitialized();
    return _prefs.getBool(_keyBiometricAuth) ?? false;
  }
  
  static set biometricAuth(bool value) {
    _checkInitialized();
    _prefs.setBool(_keyBiometricAuth, value);
  }
  
  // Sync settings
  static bool get autoSync {
    _checkInitialized();
    return _prefs.getBool(_keyAutoSync) ?? true;
  }
  
  static set autoSync(bool value) {
    _checkInitialized();
    _prefs.setBool(_keyAutoSync, value);
  }
  
  static String get syncFrequency {
    _checkInitialized();
    return _prefs.getString(_keySyncFrequency) ?? 'daily';
  }
  
  static set syncFrequency(String value) {
    _checkInitialized();
    _prefs.setString(_keySyncFrequency, value);
  }
  
  // Data usage
  static bool get dataUsage {
    _checkInitialized();
    return _prefs.getBool(_keyDataUsage) ?? false;
  }
  
  static set dataUsage(bool value) {
    _checkInitialized();
    _prefs.setBool(_keyDataUsage, value);
  }
  
  // Offline mode
  static bool get offlineMode {
    _checkInitialized();
    return _prefs.getBool(_keyOfflineMode) ?? false;
  }
  
  static set offlineMode(bool value) {
    _checkInitialized();
    _prefs.setBool(_keyOfflineMode, value);
  }
  
  // Filters
  static String? get selectedProgram {
    _checkInitialized();
    return _prefs.getString(_keySelectedProgram);
  }
  
  static set selectedProgram(String? value) {
    _checkInitialized();
    if (value == null) {
      _prefs.remove(_keySelectedProgram);
    } else {
      _prefs.setString(_keySelectedProgram, value);
    }
  }
  
  static String? get selectedBuilding {
    _checkInitialized();
    return _prefs.getString(_keySelectedBuilding);
  }
  
  static set selectedBuilding(String? value) {
    _checkInitialized();
    if (value == null) {
      _prefs.remove(_keySelectedBuilding);
    } else {
      _prefs.setString(_keySelectedBuilding, value);
    }
  }
  
  // Helper methods
  static Future<bool> containsKey(String key) async {
    _checkInitialized();
    return _prefs.containsKey(key);
  }
  
  static dynamic getValue(String key) {
    _checkInitialized();
    return _prefs.get(key);
  }
  
  static Future<bool> setValue(String key, dynamic value) async {
    _checkInitialized();
    
    if (value == null) {
      return await _prefs.remove(key);
    } else if (value is String) {
      return await _prefs.setString(key, value);
    } else if (value is int) {
      return await _prefs.setInt(key, value);
    } else if (value is double) {
      return await _prefs.setDouble(key, value);
    } else if (value is bool) {
      return await _prefs.setBool(key, value);
    } else if (value is List<String>) {
      return await _prefs.setStringList(key, value);
    } else {
      throw ArgumentError('Unsupported value type');
    }
  }
  
  // Clear all preferences
  static Future<void> clearAll() async {
    _checkInitialized();
    await _prefs.clear();
  }
  
  // Clear only auth data
  static Future<void> clearAuthData() async {
    _checkInitialized();
    await _prefs.remove(_keyAuthToken);
    await _prefs.remove(_keyUserData);
  }
  
  // Clear cache data
  static Future<void> clearCache() async {
    _checkInitialized();
    await _prefs.remove(_keyLastSync);
    await _prefs.remove(_keySelectedProgram);
    await _prefs.remove(_keySelectedBuilding);
  }
  
  // Clear user preferences
  static Future<void> clearUserPreferences() async {
    _checkInitialized();
    await _prefs.remove(_keyDefaultView);
    await _prefs.remove(_keyShowCompleted);
    await _prefs.remove(_keySelectedProgram);
    await _prefs.remove(_keySelectedBuilding);
  }
  
  // Export preferences as Map
  static Map<String, dynamic> export() {
    _checkInitialized();
    final Map<String, dynamic> allPrefs = {};
    
    for (final key in _prefs.getKeys()) {
      allPrefs[key] = _prefs.get(key);
    }
    
    return allPrefs;
  }
}