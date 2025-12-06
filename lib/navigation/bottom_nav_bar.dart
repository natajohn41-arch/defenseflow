import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    // Définir les items selon le rôle
    List<BottomNavigationBarItem> items = [];
    
    if (authProvider.isAdmin) {
      items = [
        const BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.people),
          label: 'Étudiants',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.schedule),
          label: 'Soutenances',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.meeting_room),
          label: 'Salles',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profil',
        ),
      ];
    } else if (authProvider.isProfessor) {
      items = [
        const BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.people),
          label: 'Étudiants',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.schedule),
          label: 'Soutenances',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.assignment),
          label: 'Évaluations',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profil',
        ),
      ];
    } else {
      // Étudiant
      items = [
        const BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.assignment),
          label: 'Mon mémoire',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.schedule),
          label: 'Soutenance',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.message),
          label: 'Messages',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profil',
        ),
      ];
    }
    
    return BottomNavigationBar(
      items: items,
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Theme.of(context).primaryColor,
      unselectedItemColor: Colors.grey,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      backgroundColor: Colors.white,
      elevation: 8,
    );
  }
}