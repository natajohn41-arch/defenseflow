// lib/main.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/student_provider.dart';
import 'providers/defense_provider.dart';
import 'providers/room_provider.dart';
import 'providers/calendar_provider.dart';
import 'providers/theme_provider.dart';

// Views
import 'views/auth/login_screen.dart';
import 'views/auth/register_screen.dart';
import 'views/dashboard/admin_dashboard.dart';
import 'views/dashboard/professor_dashboard.dart';
import 'views/dashboard/student_dashboard.dart';
import 'views/student/student_list_screen.dart';
import 'views/student/student_detail_screen.dart';
import 'views/student/add_edit_student_screen.dart';
import 'views/student/student_thesis_screen.dart';
import 'views/defense/defense_calendar_screen.dart';
import 'views/defense/defense_list_screen.dart';
import 'views/defense/defense_detail_screen.dart';
import 'views/defense/add_edit_defense_screen.dart';
import 'views/defense/jury_assignment_screen.dart';
import 'views/room/room_list_screen.dart';
import 'views/room/room_booking_screen.dart';
import 'views/room/room_calendar_screen.dart';
import 'views/settings/settings_screen.dart';
import 'views/settings/profile_screen.dart';

// Models
import 'models/student.dart';
import 'models/defense.dart';
import 'models/user.dart';

// Theme
import 'theme/app_theme.dart';

// Services
import 'services/database/preferences.dart';

// Navigation
import 'navigation/app_router.dart';

// Constants
import 'constants/app_constants.dart';

void main() async {
  // Initialiser Flutter
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialiser les préférences
  await Preferences.init();
  
  runApp(const DefenseFlowApp());
}

class DefenseFlowApp extends StatelessWidget {
  const DefenseFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => DefenseProvider()),
        ChangeNotifierProvider(create: (_) => RoomProvider()),
        ChangeNotifierProvider(create: (_) => CalendarProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: AppConstants.showDebugBanner,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: themeProvider.themeMode,
            initialRoute: '/',
            onGenerateRoute: AppRouter.generateRoute,
            navigatorKey: AppRouter.navigatorKey,
            builder: (context, child) {
              return GestureDetector(
                onTap: () {
                  // Dismiss keyboard when tapping outside
                  FocusScopeNode currentFocus = FocusScope.of(context);
                  if (!currentFocus.hasPrimaryFocus && 
                      currentFocus.focusedChild != null) {
                    currentFocus.focusedChild?.unfocus();
                  }
                },
                child: child,
              );
            },
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _errorOccurred = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    try {
      // Vérifier si l'utilisateur est déjà connecté
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.loadUserFromStorage();
      
      // Charger le thème
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      final isDarkMode = Preferences.isDarkMode;
      themeProvider.setDarkMode(isDarkMode);
      
      // Charger les données initiales si connecté
      if (authProvider.isAuthenticated) {
        await _loadInitialData(authProvider);
      }
      
      setState(() {
        _isLoading = false;
        _errorOccurred = false;
      });
    } catch (e) {
      print('❌ Erreur lors de l\'initialisation: $e');
      setState(() {
        _isLoading = false;
        _errorOccurred = true;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _loadInitialData(AuthProvider authProvider) async {
    try {
      // Charger les données initiales en fonction du rôle
      switch (authProvider.user?.role) {
        case UserRole.admin:
          await _loadAdminData();
          break;
        case UserRole.professor:
          await _loadProfessorData(authProvider.user!.id);
          break;
        case UserRole.student:
          await _loadStudentData(authProvider.user!.id);
          break;
        default:
          break;
      }
    } catch (e) {
      print('⚠️ Erreur lors du chargement des données initiales: $e');
      // Ne pas bloquer l'application si le chargement des données échoue
    }
  }

  Future<void> _loadAdminData() async {
    // Charger les données nécessaires pour l'admin
    final studentProvider = Provider.of<StudentProvider>(context, listen: false);
    final defenseProvider = Provider.of<DefenseProvider>(context, listen: false);
    
    await Future.wait([
      studentProvider.loadStudents(),
      defenseProvider.loadDefenses(),
    ]);
  }

  Future<void> _loadProfessorData(String professorId) async {
    // Charger les données nécessaires pour le professeur
    final defenseProvider = Provider.of<DefenseProvider>(context, listen: false);
    await defenseProvider.loadDefensesByJury(professorId);
  }

  Future<void> _loadStudentData(String studentId) async {
    // Charger les données nécessaires pour l'étudiant
    final studentProvider = Provider.of<StudentProvider>(context, listen: false);
    final defenseProvider = Provider.of<DefenseProvider>(context, listen: false);
    
    await Future.wait([
      studentProvider.loadStudentById(studentId),
      defenseProvider.loadDefensesByStudent(studentId),
    ]);
  }

  void _retryInit() {
    setState(() {
      _isLoading = true;
      _errorOccurred = false;
      _errorMessage = null;
    });
    _initApp();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SplashScreen();
    }

    if (_errorOccurred) {
      return ErrorScreen(
        errorMessage: _errorMessage,
        onRetry: _retryInit,
      );
    }

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Si l'utilisateur n'est pas authentifié, afficher l'écran de login
        if (!authProvider.isAuthenticated) {
          return const LoginScreen();
        }

        // Si authentifié, rediriger vers le dashboard approprié
        return const DashboardWrapper();
      },
    );
  }
}

class DashboardWrapper extends StatelessWidget {
  const DashboardWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;
        
        if (user == null) {
          return const LoginScreen();
        }

        // Navigation vers le dashboard approprié
        WidgetsBinding.instance.addPostFrameCallback((_) {
          switch (user.role) {
            case UserRole.admin:
              AppRouter.pushReplacementNamed('/admin-dashboard');
              break;
            case UserRole.professor:
              AppRouter.pushReplacementNamed('/professor-dashboard');
              break;
            case UserRole.student:
              AppRouter.pushReplacementNamed('/student-dashboard');
              break;
            case UserRole.coordinator:
              AppRouter.pushReplacementNamed('/admin-dashboard');
              break;
            case UserRole.secretary:
              AppRouter.pushReplacementNamed('/admin-dashboard');
              break;
            default:
              AppRouter.pushReplacementNamed('/login');
              break;
          }
        });

        // Retourner un écran vide pendant la redirection
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo de l'application
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.school,
                size: 64,
                color: Color(0xFF2E7D32),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Nom de l'application
            const Text(
              'DefenseFlow',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Slogan
            const Text(
              'Gestion de soutenances académiques',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                fontStyle: FontStyle.italic,
              ),
            ),
            
            const SizedBox(height: 48),
            
            // Indicateur de chargement
            SizedBox(
              width: 60,
              height: 60,
              child: Stack(
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const Center(
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Informations de version
            const Text(
              'Version ${AppConstants.appVersion}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white60,
              ),
            ),
            
            const SizedBox(height: 4),
            
            // Copyright
            const Text(
              '© 2024 ENEAM',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorScreen extends StatelessWidget {
  final String? errorMessage;
  final VoidCallback onRetry;
  
  const ErrorScreen({
    super.key,
    this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icône d'erreur
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.red,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Titre
              const Text(
                'Oups !',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Message d'erreur
              Text(
                errorMessage ?? 'Une erreur est survenue lors du démarrage',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Boutons d'action
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Bouton réessayer
                  ElevatedButton(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.refresh, size: 20),
                        SizedBox(width: 8),
                        Text('Réessayer'),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Bouton paramètres
                  OutlinedButton(
                    onPressed: () {
                      // Naviguer vers les paramètres
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      side: const BorderSide(color: Colors.blue),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.settings, size: 20),
                        SizedBox(width: 8),
                        Text('Paramètres'),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Lien de support
              TextButton(
                onPressed: () {
                  // Ouvrir l'email de support
                },
                child: const Text(
                  'Contacter le support',
                  style: TextStyle(
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget de garde pour les routes protégées
class ProtectedRoute extends StatelessWidget {
  final Widget child;
  final List<UserRole> allowedRoles;
  
  const ProtectedRoute({
    super.key,
    required this.child,
    this.allowedRoles = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Vérifier si l'utilisateur est authentifié
        if (!authProvider.isAuthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            AppRouter.pushReplacementNamed('/login');
          });
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        // Vérifier si l'utilisateur a le rôle requis
        final user = authProvider.user;
        if (user != null && allowedRoles.isNotEmpty && !allowedRoles.contains(user.role)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            AppRouter.pushReplacementNamed('/unauthorized');
          });
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        return child;
      },
    );
  }
}

// Widget de garde pour les routes publiques (non authentifiées)
class PublicRoute extends StatelessWidget {
  final Widget child;
  
  const PublicRoute({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Si l'utilisateur est déjà authentifié, rediriger vers le dashboard
        if (authProvider.isAuthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            AppRouter.pushReplacementNamed('/dashboard');
          });
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        return child;
      },
    );
  }
}