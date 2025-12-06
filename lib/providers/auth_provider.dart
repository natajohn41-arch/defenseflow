import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/auth_response.dart';
import '../services/api/auth_service.dart';

class AuthProvider with ChangeNotifier, DiagnosticableTreeMixin {
  User? _user;
  String? _authToken;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  User? get user => _user;
  String? get authToken => _authToken;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;

  final AuthService _authService = AuthService();

  AuthProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _loadFromStorage();
      
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Erreur d\'initialisation: $e';
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Charger le token
      _authToken = prefs.getString('auth_token');
      
      // Charger l'utilisateur
      final userJson = prefs.getString('user_data');
      if (userJson != null && userJson.isNotEmpty) {
        final Map<String, dynamic> userMap = json.decode(userJson);
        _user = User.fromJson(userMap);
      }
      
      if (kDebugMode) {
        print('AuthProvider: Données chargées du stockage');
        print('AuthProvider: Utilisateur: ${_user?.email}');
        print('AuthProvider: Token présent: ${_authToken != null}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('AuthProvider: Erreur chargement stockage: $e');
      }
      // En cas d'erreur, on nettoie les données potentiellement corrompues
      await _clearStorage();
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (_user != null) {
        await prefs.setString('user_data', json.encode(_user!.toJson()));
      }
      
      if (_authToken != null) {
        await prefs.setString('auth_token', _authToken!);
      }
      
      if (kDebugMode) {
        print('AuthProvider: Données sauvegardées dans le stockage');
      }
    } catch (e) {
      if (kDebugMode) {
        print('AuthProvider: Erreur sauvegarde stockage: $e');
      }
    }
  }

  Future<void> _clearStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_data');
      await prefs.remove('auth_token');
      
      if (kDebugMode) {
        print('AuthProvider: Stockage nettoyé');
      }
    } catch (e) {
      if (kDebugMode) {
        print('AuthProvider: Erreur nettoyage stockage: $e');
      }
    }
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.login(email, password);
      
      _isLoading = false;

      if (response.success && response.user != null && response.token != null) {
        _user = response.user;
        _authToken = response.token;
        
        await _saveToStorage();
        
        notifyListeners();
        return response;
      } else {
        _error = response.message ?? 'Erreur de connexion';
        notifyListeners();
        return response;
      }
    } catch (e) {
      _isLoading = false;
      _error = 'Erreur de connexion: ${e.toString()}';
      notifyListeners();
      return AuthResponse(
        user: null,
        token: null,
        message: 'Erreur de connexion: ${e.toString()}',
        success: false,
      );
    }
  }

  Future<AuthResponse> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String role,
    String? phone,
    String? department,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.register(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        role: role,
        phone: phone,
        department: department,
      );

      _isLoading = false;

      if (response.success && response.user != null && response.token != null) {
        _user = response.user;
        _authToken = response.token;
        
        await _saveToStorage();
        
        notifyListeners();
        return response;
      } else {
        _error = response.message ?? 'Erreur d\'inscription';
        notifyListeners();
        return response;
      }
    } catch (e) {
      _isLoading = false;
      _error = 'Erreur d\'inscription: ${e.toString()}';
      notifyListeners();
      return AuthResponse(
        user: null,
        token: null,
        message: 'Erreur d\'inscription: ${e.toString()}',
        success: false,
      );
    }
  }

  Future<void> logout() async {
    try {
      // Optionnel: Appeler l'API de déconnexion
      await _authService.logout(token: _authToken);
    } catch (e) {
      // On continue même si l'API échoue
      if (kDebugMode) {
        print('AuthProvider: Erreur logout API: $e');
      }
    }

    // Nettoyer localement
    _user = null;
    _authToken = null;
    _error = null;
    
    await _clearStorage();
    
    notifyListeners();
  }

  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? department,
    String? profilePictureUrl,
  }) async {
    if (_user == null || _authToken == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final updatedUser = _user!.copyWith(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        department: department,
        profilePictureUrl: profilePictureUrl,
      );
      
      _user = updatedUser;
      await _saveToStorage();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Erreur mise à jour profil: $e';
      notifyListeners();
    }
  }

  // Vérifications d'état
  bool get isAuthenticated => _user != null && _authToken != null;
  
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isProfessor => _user?.isProfessor ?? false;
  bool get isStudent => _user?.isStudent ?? false;
  bool get isDepartmentHead => _user?.isDepartmentHead ?? false;
  bool get isSecretary => _user?.isSecretary ?? false;

  // Méthodes utilitaires
  Future<void> refreshUserData() async {
    if (!isAuthenticated) return;
    
    _isLoading = true;
    notifyListeners();

    try {
      // Ici vous pourriez appeler une API pour rafraîchir les données utilisateur
      // Pour l'instant, on recharge juste du stockage
      await _loadFromStorage();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Erreur rafraîchissement: $e';
      notifyListeners();
    }
  }

  // Pour le débogage
  void debugPrintState() {
    if (kDebugMode) {
      print('=== AuthProvider State ===');
      print('Initialized: $_isInitialized');
      print('Loading: $_isLoading');
      print('Authenticated: $isAuthenticated');
      print('User: ${_user?.email}');
      print('Role: ${_user?.role.displayName}');
      print('Token présent: ${_authToken != null}');
      print('Error: $_error');
      print('==========================');
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('userId', _user?.id));
    properties.add(StringProperty('userEmail', _user?.email));
    properties.add(EnumProperty('userRole', _user?.role));
    properties.add(DiagnosticsProperty<bool>('isAuthenticated', isAuthenticated));
    properties.add(DiagnosticsProperty<bool>('isLoading', _isLoading));
  }
}