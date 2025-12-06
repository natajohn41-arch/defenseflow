import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../utils/validators.dart';
import '../../utils/date_formatters.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _showPasswordFields = false;
  bool _isEditing = false;
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
  
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }
  
  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
  
  void _loadUserData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    
    if (user != null) {
      _firstNameController.text = user.firstName;
      _lastNameController.text = user.lastName;
      _emailController.text = user.email;
      _phoneController.text = user.phone ?? '';
    }
  }
  
  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la sélection: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  Future<void> _takePhoto() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la prise de photo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final updatedData = {
        'firstName': _firstNameController.text.trim(),
        'lastName': _lastNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim().isNotEmpty 
            ? _phoneController.text.trim() 
            : null,
      };
      
      final success = await authProvider.updateProfile(updatedData, _profileImage);
      
      if (success && mounted) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil mis à jour avec succès'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la mise à jour'),
            backgroundColor: Colors.red,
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
        setState(() => _isLoading = false);
      }
    }
  }
  
  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.changePassword(
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
      );
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mot de passe changé avec succès'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        setState(() {
          _showPasswordFields = false;
          _currentPasswordController.clear();
          _newPasswordController.clear();
          _confirmPasswordController.clear();
        });
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors du changement de mot de passe'),
            backgroundColor: Colors.red,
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
        setState(() => _isLoading = false);
      }
    }
  }
  
  String? _validateConfirmPassword(String? value) {
    if (_showPasswordFields && value != _newPasswordController.text) {
      return 'Les mots de passe ne correspondent pas';
    }
    return null;
  }
  
  void _cancelEdit() {
    setState(() {
      _isEditing = false;
      _loadUserData();
      _profileImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Mon profil',
        actions: [
          if (!_isEditing && user != null)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Modifier le profil',
              onPressed: () => setState(() => _isEditing = true),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section avatar et informations de base
              _buildProfileHeader(user, theme),
              
              const SizedBox(height: 32),
              
              // Informations personnelles
              if (!_isEditing) _buildPersonalInfoView(user),
              if (_isEditing) _buildPersonalInfoEdit(),
              
              const SizedBox(height: 32),
              
              // Changement de mot de passe
              if (_isEditing) _buildPasswordSection(),
              
              const SizedBox(height: 32),
              
              // Informations du compte
              _buildAccountInfo(user),
              
              const SizedBox(height: 32),
              
              // Boutons
              if (_isEditing) _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildProfileHeader(User? user, ThemeData theme) {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: theme.primaryColor.withOpacity(0.1),
                backgroundImage: _profileImage != null
                    ? FileImage(_profileImage!)
                    : (user?.profilePictureUrl != null
                        ? NetworkImage(user!.profilePictureUrl!)
                        : null) as ImageProvider?,
                child: _profileImage == null && user?.profilePictureUrl == null
                    ? Text(
                        user?.firstName.substring(0, 1).toUpperCase() ?? 'U',
                        style: TextStyle(
                          fontSize: 40,
                          color: theme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              
              if (_isEditing)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: PopupMenuButton<String>(
                      icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      iconSize: 20,
                      padding: const EdgeInsets.all(8),
                      onSelected: (value) {
                        if (value == 'gallery') {
                          _pickImage();
                        } else if (value == 'camera') {
                          _takePhoto();
                        } else if (value == 'remove' && user?.profilePictureUrl != null) {
                          setState(() => _profileImage = null);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'gallery',
                          child: Row(
                            children: [
                              Icon(Icons.photo_library, size: 20),
                              SizedBox(width: 8),
                              Text('Galerie'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'camera',
                          child: Row(
                            children: [
                              Icon(Icons.camera_alt, size: 20),
                              SizedBox(width: 8),
                              Text('Appareil photo'),
                            ],
                          ),
                        ),
                        if (user?.profilePictureUrl != null)
                          const PopupMenuItem(
                            value: 'remove',
                            child: Row(
                              children: [
                                Icon(Icons.delete, size: 20, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Supprimer', style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Text(
            user?.fullName ?? 'Utilisateur',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          Text(
            user?.email ?? '',
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _getRoleColor(user?.role),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              user?.role.toUpperCase() ?? 'UTILISATEUR',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPersonalInfoView(User? user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Informations personnelles',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        const SizedBox(height: 16),
        
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildInfoRow(
                  icon: Icons.person,
                  label: 'Nom complet',
                  value: user?.fullName ?? 'Non spécifié',
                ),
                _buildInfoRow(
                  icon: Icons.email,
                  label: 'Email',
                  value: user?.email ?? 'Non spécifié',
                ),
                if (user?.phone != null && user!.phone!.isNotEmpty)
                  _buildInfoRow(
                    icon: Icons.phone,
                    label: 'Téléphone',
                    value: user.phone!,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildPersonalInfoEdit() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Modifier les informations',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        const SizedBox(height: 16),
        
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: _firstNameController,
                labelText: 'Prénom',
                hintText: 'Votre prénom',
                validator: Validators.validateName,
                enabled: _isEditing,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: CustomTextField(
                controller: _lastNameController,
                labelText: 'Nom',
                hintText: 'Votre nom',
                validator: Validators.validateName,
                enabled: _isEditing,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        CustomTextField(
          controller: _emailController,
          labelText: 'Email',
          hintText: 'votre@email.com',
          validator: Validators.validateEmail,
          keyboardType: TextInputType.emailAddress,
          enabled: _isEditing,
        ),
        
        const SizedBox(height: 16),
        
        CustomTextField(
          controller: _phoneController,
          labelText: 'Téléphone',
          hintText: '+229 01 02 03 04',
          validator: Validators.validatePhone,
          keyboardType: TextInputType.phone,
          enabled: _isEditing,
        ),
      ],
    );
  }
  
  Widget _buildPasswordSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Changement de mot de passe',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: Icon(
                _showPasswordFields ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () {
                setState(() {
                  _showPasswordFields = !_showPasswordFields;
                });
              },
            ),
          ],
        ),
        
        if (_showPasswordFields) ...[
          const SizedBox(height: 16),
          
          CustomTextField(
            controller: _currentPasswordController,
            labelText: 'Mot de passe actuel',
            hintText: 'Entrez votre mot de passe actuel',
            obscureText: true,
            validator: (value) {
              if (_showPasswordFields && (value == null || value.isEmpty)) {
                return 'Le mot de passe actuel est requis';
              }
              return null;
            },
          ),
          
          const SizedBox(height: 16),
          
          CustomTextField(
            controller: _newPasswordController,
            labelText: 'Nouveau mot de passe',
            hintText: 'Entrez votre nouveau mot de passe',
            obscureText: true,
            validator: (value) {
              if (_showPasswordFields) {
                return Validators.validatePassword(value);
              }
              return null;
            },
          ),
          
          const SizedBox(height: 16),
          
          CustomTextField(
            controller: _confirmPasswordController,
            labelText: 'Confirmer le nouveau mot de passe',
            hintText: 'Retapez votre nouveau mot de passe',
            obscureText: true,
            validator: _validateConfirmPassword,
          ),
        ],
      ],
    );
  }
  
  Widget _buildAccountInfo(User? user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Informations du compte',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        const SizedBox(height: 16),
        
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildInfoRow(
                  icon: Icons.date_range,
                  label: 'Date de création',
                  value: user?.createdAt != null
                      ? DateFormatters.formatDateTime(user!.createdAt!)
                      : 'Non disponible',
                ),
                _buildInfoRow(
                  icon: Icons.update,
                  label: 'Dernière mise à jour',
                  value: user?.updatedAt != null
                      ? DateFormatters.formatDateTime(user!.updatedAt!)
                      : 'Non disponible',
                ),
                _buildInfoRow(
                  icon: Icons.verified_user,
                  label: 'Statut du compte',
                  value: user?.isActive == true ? 'Actif' : 'Inactif',
                  valueColor: user?.isActive == true ? Colors.green : Colors.red,
                ),
                if (user?.lastLogin != null)
                  _buildInfoRow(
                    icon: Icons.login,
                    label: 'Dernière connexion',
                    value: DateFormatters.formatDateTime(user!.lastLogin!),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'Annuler',
                onPressed: _cancelEdit,
                isFullWidth: true,
                backgroundColor: Colors.grey,
                isLoading: _isLoading,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomButton(
                text: _showPasswordFields ? 'Changer le mot de passe' : 'Enregistrer',
                onPressed: _isLoading 
                    ? null 
                    : _showPasswordFields ? _changePassword : _updateProfile,
                isFullWidth: true,
                isLoading: _isLoading,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        if (!_showPasswordFields)
          OutlinedButton(
            onPressed: () {
              setState(() => _showPasswordFields = true);
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
            child: const Text('Changer mon mot de passe'),
          ),
      ],
    );
  }
  
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    color: valueColor ?? Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Color _getRoleColor(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return Colors.red;
      case 'professor':
        return Colors.blue;
      case 'student':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}