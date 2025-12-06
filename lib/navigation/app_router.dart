import 'package:flutter/material.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/register_screen.dart';
import '../views/dashboard/admin_dashboard.dart';
import '../views/dashboard/student_dashboard.dart';
import '../views/dashboard/professor_dashboard.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );
      case '/login':
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );
      case '/register':
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
        );
      case '/home':
        return MaterialPageRoute(
          builder: (context) {
            final authProvider = Provider.of<AuthProvider>(context);
            final user = authProvider.user;
            
            // Rediriger selon le rôle
            if (user == null) {
              return const LoginScreen();
            }
            
            switch (user.role) {
              case 'admin':
                return const AdminDashboard();
              case 'professor':
                return const ProfessorDashboard();
              case 'student':
                return const StudentDashboard();
              default:
                return const LoginScreen();
            }
          },
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route ${settings.name} non trouvée'),
            ),
          ),
        );
    }
  }
}