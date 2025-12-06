import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../constants/app_constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _defenseReminders = true;
  bool _emailNotifications = true;
  bool _appUpdatesEnabled = false;
  String _language = 'fr';
  bool _isSaving = false;
  
  final List<Map<String, String>> _languages = [
    {'code': 'fr', 'name': 'Français'},
    {'code': 'en', 'name': 'English'},
    {'code': 'es', 'name': 'Español'},
  ];
  
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }
  
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
        _defenseReminders = prefs.getBool('defense_reminders') ?? true;
        _emailNotifications = prefs.getBool('email_notifications') ?? true;
        _appUpdatesEnabled = prefs.getBool('app_updates') ?? false;
        _language = prefs.getString('language') ?? 'fr';
      });
    } catch (e) {
      // Utiliser les valeurs par défaut en cas d'erreur
    }
  }
  
  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.setBool('notifications_enabled', _notificationsEnabled),
        prefs.setBool('defense_reminders', _defenseReminders),
        prefs.setBool('email_notifications', _emailNotifications),
        prefs.setBool('app_updates', _appUpdatesEnabled),
        prefs.setString('language', _language),
      ]);
      
      // Mettre à jour le thème si nécessaire
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      final darkMode = prefs.getBool('dark_mode') ?? false;
      await themeProvider.setTheme(darkMode);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Paramètres sauvegardés avec succès'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
  
  Future<void> _showLanguageDialog() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choisir la langue'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _languages.map((lang) {
            return RadioListTile<String>(
              value: lang['code']!,
              groupValue: _language,
              title: Text(lang['name']!),
              onChanged: (value) {
                if (value != null) {
                  Navigator.pop(context, value);
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
    
    if (result != null && mounted) {
      setState(() => _language = result);
    }
  }
  
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _logout();
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }
  
  Future<void> _logout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();
    
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context, 
        '/login', 
        (route) => false
      );
    }
  }
  
  Future<void> _showDeleteAccountDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le compte'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cette action est irréversible !'),
            SizedBox(height: 8),
            Text('Toutes vos données seront définitivement supprimées.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    
    if (result == true && mounted) {
      _deleteAccount();
    }
  }
  
  Future<void> _deleteAccount() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.deleteAccount();
    
    if (success && mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context, 
        '/login', 
        (route) => false
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Compte supprimé avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
  
  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Paramètres',
        showBackButton: true,
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Section notifications
                _buildSection(
                  title: 'Notifications',
                  children: [
                    SwitchListTile(
                      title: const Text('Notifications push'),
                      subtitle: const Text('Recevoir des notifications dans l\'application'),
                      value: _notificationsEnabled,
                      onChanged: (value) {
                        setState(() => _notificationsEnabled = value);
                      },
                      secondary: const Icon(Icons.notifications),
                    ),
                    
                    SwitchListTile(
                      title: const Text('Rappels de soutenances'),
                      subtitle: const Text('Recevoir des rappels pour les soutenances'),
                      value: _defenseReminders,
                      onChanged: _notificationsEnabled ? (value) {
                        setState(() => _defenseReminders = value);
                      } : null,
                      secondary: const Icon(Icons.event_available),
                    ),
                    
                    SwitchListTile(
                      title: const Text('Notifications email'),
                      subtitle: const Text('Recevoir des notifications par email'),
                      value: _emailNotifications,
                      onChanged: _notificationsEnabled ? (value) {
                        setState(() => _emailNotifications = value);
                      } : null,
                      secondary: const Icon(Icons.email),
                    ),
                    
                    SwitchListTile(
                      title: const Text('Mises à jour de l\'application'),
                      subtitle: const Text('Recevoir des notifications pour les mises à jour'),
                      value: _appUpdatesEnabled,
                      onChanged: (value) {
                        setState(() => _appUpdatesEnabled = value);
                      },
                      secondary: const Icon(Icons.system_update),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Section apparence
                _buildSection(
                  title: 'Apparence',
                  children: [
                    SwitchListTile(
                      title: const Text('Mode sombre'),
                      subtitle: const Text('Activer le mode sombre'),
                      value: themeProvider.isDarkMode,
                      onChanged: (value) async {
                        await themeProvider.setTheme(value);
                      },
                      secondary: Icon(
                        themeProvider.isDarkMode 
                            ? Icons.dark_mode 
                            : Icons.light_mode,
                      ),
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.language),
                      title: const Text('Langue'),
                      subtitle: Text(
                        _languages.firstWhere(
                          (lang) => lang['code'] == _language,
                          orElse: () => _languages.first,
                        )['name']!,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _showLanguageDialog,
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Section compte
                _buildSection(
                  title: 'Compte',
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text('Mon profil'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pushNamed(context, '/profile');
                      },
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.security),
                      title: const Text('Sécurité'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pushNamed(context, '/security');
                      },
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.privacy_tip),
                      title: const Text('Confidentialité'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pushNamed(context, '/privacy');
                      },
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Section application
                _buildSection(
                  title: 'Application',
                  children: [
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text('Aide & Support'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pushNamed(context, '/help');
                      },
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.description),
                      title: const Text('Conditions d\'utilisation'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pushNamed(context, '/terms');
                      },
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.policy),
                      title: const Text('Politique de confidentialité'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pushNamed(context, '/privacy-policy');
                      },
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('À propos'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        _showAboutDialog();
                      },
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.feedback),
                      title: const Text('Donner votre avis'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        _launchUrl('mailto:${AppConstants.supportEmail}');
                      },
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Boutons d'action
                Column(
                  children: [
                    ElevatedButton(
                      onPressed: _saveSettings,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: theme.primaryColor,
                      ),
                      child: const Text('Sauvegarder les paramètres'),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    OutlinedButton(
                      onPressed: _showLogoutDialog,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        side: BorderSide(color: theme.colorScheme.error),
                      ),
                      child: Text(
                        'Déconnexion',
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    TextButton(
                      onPressed: _showDeleteAccountDialog,
                      child: Text(
                        'Supprimer mon compte',
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Version
                    Center(
                      child: Text(
                        'Version ${AppConstants.appVersion}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
  
  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 8),
            
            ...children,
          ],
        ),
      ),
    );
  }
  
  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('À propos'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.blue[100],
                  child: const Icon(
                    Icons.school,
                    size: 40,
                    color: Colors.blue,
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              Center(
                child: Text(
                  AppConstants.appName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              
              const SizedBox(height: 8),
              
              Center(
                child: Text(
                  'Version ${AppConstants.appVersion}',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
              
              const SizedBox(height: 24),
              
              const Text(
                'Description',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              
              const SizedBox(height: 8),
              
              const Text(
                'Système de gestion des mémoires et soutenances pour établissements universitaires.',
                textAlign: TextAlign.justify,
              ),
              
              const SizedBox(height: 16),
              
              const Text(
                'Développé par',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              
              const SizedBox(height: 8),
              
              const Text(AppConstants.developerName),
              const SizedBox(height: 4),
              Text(AppConstants.developerEmail),
              
              const SizedBox(height: 16),
              
              const Text(
                'Support',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(AppConstants.supportEmail),
              const SizedBox(height: 4),
              Text(AppConstants.supportPhone),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          TextButton(
            onPressed: () => _launchUrl(AppConstants.websiteUrl),
            child: const Text('Site web'),
          ),
        ],
      ),
    );
  }
}