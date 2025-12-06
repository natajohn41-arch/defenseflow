import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../constants/route_names.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header avec informations utilisateur
          UserAccountsDrawerHeader(
            accountName: Text(
              '${user?.firstName ?? ''} ${user?.lastName ?? ''}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                user?.firstName?.substring(0, 1) ?? 'U',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            decoration: const BoxDecoration(
              color: Colors.blue,
            ),
          ),
          
          // Section Dashboard
          const Padding(
            padding: EdgeInsets.only(left: 16, top: 16, bottom: 8),
            child: Text(
              'Tableau de bord',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.popAndPushNamed(context, RouteNames.home);
            },
          ),
          
          // Section Gestion
          const Padding(
            padding: EdgeInsets.only(left: 16, top: 16, bottom: 8),
            child: Text(
              'Gestion',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          if (authProvider.isAdmin || authProvider.isProfessor) ...[
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Étudiants'),
              onTap: () {
                Navigator.popAndPushNamed(context, RouteNames.studentList);
              },
            ),
          ],
          
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Soutenances'),
            onTap: () {
              Navigator.popAndPushNamed(context, RouteNames.defenseCalendar);
            },
          ),
          
          if (authProvider.isAdmin) ...[
            ListTile(
              leading: const Icon(Icons.meeting_room),
              title: const Text('Salles'),
              onTap: () {
                // TODO: Naviguer vers gestion salles
              },
            ),
          ],
          
          // Section Personnelle
          const Padding(
            padding: EdgeInsets.only(left: 16, top: 16, bottom: 8),
            child: Text(
              'Personnel',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Mon profil'),
            onTap: () {
              // TODO: Naviguer vers profil
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Paramètres'),
            onTap: () {
              // TODO: Naviguer vers paramètres
            },
          ),
          
          const Divider(),
          
          // Déconnexion
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Déconnexion', style: TextStyle(color: Colors.red)),
            onTap: () {
              authProvider.logout();
              Navigator.popAndPushNamed(context, RouteNames.login);
            },
          ),
        ],
      ),
    );
  }
}