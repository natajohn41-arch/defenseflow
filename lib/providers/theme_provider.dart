import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppTheme {
  light,
  dark,
  system;

  String get displayName {
    switch (this) {
      case AppTheme.light:
        return 'Clair';
      case AppTheme.dark:
        return 'Sombre';
      case AppTheme.system:
        return 'Système';
    }
  }

  bool get isLight => this == AppTheme.light;
  bool get isDark => this == AppTheme.dark;
  bool get isSystem => this == AppTheme.system;
}

class ThemeProvider with ChangeNotifier, DiagnosticableTreeMixin {
  AppTheme _currentTheme = AppTheme.system;
  bool _useMaterial3 = true;
  Color? _primaryColor;
  Color? _accentColor;
  double _fontScale = 1.0;

  AppTheme get currentTheme => _currentTheme;
  bool get useMaterial3 => _useMaterial3;
  Color? get primaryColor => _primaryColor;
  Color? get accentColor => _accentColor;
  double get fontScale => _fontScale;

  // Pour les vues qui ont besoin de savoir si on est en dark mode
  bool get isDarkMode {
    switch (_currentTheme) {
      case AppTheme.light:
        return false;
      case AppTheme.dark:
        return true;
      case AppTheme.system:
        // Ici vous pourriez détecter le mode système
        // Pour l'instant, on retourne false par défaut
        return false;
    }
  }

  static const String _themeKey = 'app_theme';
  static const String _material3Key = 'use_material3';
  static const String _primaryColorKey = 'primary_color';
  static const String _accentColorKey = 'accent_color';
  static const String _fontScaleKey = 'font_scale';

  ThemeProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Charger le thème
      final themeIndex = prefs.getInt(_themeKey) ?? AppTheme.system.index;
      _currentTheme = AppTheme.values[themeIndex.clamp(0, AppTheme.values.length - 1)];
      
      // Charger Material 3
      _useMaterial3 = prefs.getBool(_material3Key) ?? true;
      
      // Charger la couleur primaire
      final primaryColorValue = prefs.getInt(_primaryColorKey);
      if (primaryColorValue != null) {
        _primaryColor = Color(primaryColorValue);
      }
      
      // Charger la couleur d'accent
      final accentColorValue = prefs.getInt(_accentColorKey);
      if (accentColorValue != null) {
        _accentColor = Color(accentColorValue);
      }
      
      // Charger l'échelle de police
      _fontScale = prefs.getDouble(_fontScaleKey) ?? 1.0;
      
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('ThemeProvider: Erreur chargement préférences: $e');
      }
    }
  }

  Future<void> _savePreference(String key, dynamic value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is String) {
        await prefs.setString(key, value);
      }
    } catch (e) {
      if (kDebugMode) {
        print('ThemeProvider: Erreur sauvegarde préférence $key: $e');
      }
    }
  }

  Future<void> setTheme(AppTheme theme) async {
    _currentTheme = theme;
    await _savePreference(_themeKey, theme.index);
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    switch (_currentTheme) {
      case AppTheme.light:
        await setTheme(AppTheme.dark);
        break;
      case AppTheme.dark:
        await setTheme(AppTheme.system);
        break;
      case AppTheme.system:
        await setTheme(AppTheme.light);
        break;
    }
  }

  Future<void> setUseMaterial3(bool useMaterial3) async {
    _useMaterial3 = useMaterial3;
    await _savePreference(_material3Key, useMaterial3);
    notifyListeners();
  }

  Future<void> setPrimaryColor(Color? color) async {
    _primaryColor = color;
    await _savePreference(_primaryColorKey, color?.value);
    notifyListeners();
  }

  Future<void> setAccentColor(Color? color) async {
    _accentColor = color;
    await _savePreference(_accentColorKey, color?.value);
    notifyListeners();
  }

  Future<void> setFontScale(double scale) async {
    _fontScale = scale.clamp(0.5, 2.0);
    await _savePreference(_fontScaleKey, _fontScale);
    notifyListeners();
  }

  Future<void> increaseFontScale() async {
    await setFontScale(_fontScale + 0.1);
  }

  Future<void> decreaseFontScale() async {
    await setFontScale(_fontScale - 0.1);
  }

  Future<void> resetToDefaults() async {
    _currentTheme = AppTheme.system;
    _useMaterial3 = true;
    _primaryColor = null;
    _accentColor = null;
    _fontScale = 1.0;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_themeKey);
    await prefs.remove(_material3Key);
    await prefs.remove(_primaryColorKey);
    await prefs.remove(_accentColorKey);
    await prefs.remove(_fontScaleKey);
    
    notifyListeners();
  }

  // Méthodes utilitaires pour obtenir les couleurs actuelles
  Color get effectivePrimaryColor {
    return _primaryColor ?? const Color(0xFF2E7D32); // Vert par défaut
  }

  Color get effectiveAccentColor {
    return _accentColor ?? const Color(0xFF4CAF50); // Vert clair par défaut
  }

  // Pour le debug
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty('currentTheme', _currentTheme));
    properties.add(DiagnosticsProperty<bool>('isDarkMode', isDarkMode));
    properties.add(DiagnosticsProperty<bool>('useMaterial3', _useMaterial3));
    properties.add(ColorProperty('primaryColor', _primaryColor));
    properties.add(ColorProperty('accentColor', _accentColor));
    properties.add(DoubleProperty('fontScale', _fontScale));
  }
}