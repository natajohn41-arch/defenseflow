import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validators.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../constants/route_names.dart';
import '../../models/user.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _departmentController = TextEditingController();
  
  UserRole _selectedRole = UserRole.student;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptTerms = false;
  
  String? _errorMessage;
  
  final List<UserRole> _availableRoles = [
    UserRole.student,
    UserRole.professor,
  ];

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  void _initializeForm() {
    // Vous pourriez pré-remplir avec des données de test en développement
    if (kDebugMode) {
      _emailController.text = 'test@example.com';
      _passwordController.text = 'password123';
      _confirmPasswordController.text = 'password123';
      _firstNameController.text = 'Jean';
      _lastNameController.text = 'Dupont';
      _phoneController.text = '+229 01 23 45 67';
      _departmentController.text = 'Informatique';
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (!_acceptTerms) {
      setState(() {
        _errorMessage = 'Vous devez accepter les conditions d\'utilisation';
      });
      return;
    }
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final authProvider = context.read<AuthProvider>();
      final response = await authProvider.register(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        role: _selectedRole.name,
        phone: _phoneController.text.trim(),
        department: _departmentController.text.trim(),
      );
      
      setState(() => _isLoading = false);
      
      if (response.success && context.mounted) {
        // Afficher un message de succès
        _showSuccessMessage(context, response.message ?? 'Inscription réussie!');
        
        // Rediriger vers la page d'accueil appropriée
        _navigateAfterRegistration(response.user?.role);
      } else if (context.mounted) {
        setState(() {
          _errorMessage = response.message ?? 'Erreur lors de l\'inscription';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Une erreur est survenue: ${e.toString()}';
      });
    }
  }

  void _showSuccessMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _navigateAfterRegistration(UserRole? role) {
    if (!context.mounted) return;
    
    Future.delayed(const Duration(milliseconds: 1500), () {
      switch (role) {
        case UserRole.admin:
          Navigator.pushReplacementNamed(context, RouteNames.adminDashboard);
          break;
        case UserRole.professor:
          Navigator.pushReplacementNamed(context, RouteNames.professorDashboard);
          break;
        case UserRole.student:
          Navigator.pushReplacementNamed(context, RouteNames.studentDashboard);
          break;
        case UserRole.departmentHead:
          Navigator.pushReplacementNamed(context, RouteNames.departmentDashboard);
          break;
        case UserRole.secretary:
          Navigator.pushReplacementNamed(context, RouteNames.secretaryDashboard);
          break;
        default:
          Navigator.pushReplacementNamed(context, RouteNames.login);
      }
    });
  }

  void _handleLogin() {
    Navigator.pushReplacementNamed(context, RouteNames.login);
  }

  void _handleTermsPressed() {
    // Ici vous pourriez ouvrir une page web ou une modale avec les conditions
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Conditions d\'utilisation'),
        content: SingleChildScrollView(
          child: Text(
            'Conditions d\'utilisation de DefenseFlow...\n\n'
            '1. Respect des données personnelles\n'
            '2. Utilisation académique uniquement\n'
            '3. Confidentialité des informations\n'
            '4. Responsabilité de l\'utilisateur\n\n'
            'En vous inscrivant, vous acceptez ces conditions.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer un compte'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 20 : 40,
            vertical: 24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête
                    _buildHeader(theme),
                    const SizedBox(height: 32),

                    // Message d'erreur
                    if (_errorMessage != null) _buildErrorCard(theme),

                    // Formulaire
                    _buildRegistrationForm(theme, isSmallScreen),

                    // Conditions d'utilisation
                    _buildTermsSection(),

                    // Bouton d'inscription
                    const SizedBox(height: 24),
                    _buildRegisterButton(),

                    // Lien vers connexion
                    const SizedBox(height: 24),
                    _buildLoginLink(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: theme.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.person_add_alt_1_rounded,
            size: 40,
            color: theme.primaryColor,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Rejoindre DefenseFlow',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Créez votre compte pour gérer vos soutenances',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildErrorCard(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade600, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: TextStyle(
                color: Colors.red.shade600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegistrationForm(ThemeData theme, bool isSmallScreen) {
    return Column(
      children: [
        // Prénom et Nom
        if (isSmallScreen)
          Column(
            children: [
              CustomTextField(
                controller: _firstNameController,
                labelText: 'Prénom',
                hintText: 'Votre prénom',
                prefixIcon: const Icon(Icons.person_outline),
                validator: (value) => Validators.validateRequired(value, 'Prénom'),
                textCapitalization: TextCapitalization.words,
                maxLength: 50,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _lastNameController,
                labelText: 'Nom',
                hintText: 'Votre nom',
                validator: (value) => Validators.validateRequired(value, 'Nom'),
                textCapitalization: TextCapitalization.words,
                maxLength: 50,
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _firstNameController,
                  labelText: 'Prénom',
                  hintText: 'Votre prénom',
                  prefixIcon: const Icon(Icons.person_outline),
                  validator: (value) => Validators.validateRequired(value, 'Prénom'),
                  textCapitalization: TextCapitalization.words,
                  maxLength: 50,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  controller: _lastNameController,
                  labelText: 'Nom',
                  hintText: 'Votre nom',
                  validator: (value) => Validators.validateRequired(value, 'Nom'),
                  textCapitalization: TextCapitalization.words,
                  maxLength: 50,
                ),
              ),
            ],
          ),

        const SizedBox(height: 20),

        // Email
        CustomTextField(
          controller: _emailController,
          labelText: 'Adresse email',
          hintText: 'exemple@universite.bj',
          prefixIcon: const Icon(Icons.email_outlined),
          validator: Validators.validateEmail,
          keyboardType: TextInputType.emailAddress,
          maxLength: 100,
          autofillHints: const [AutofillHints.email],
        ),

        const SizedBox(height: 20),

        // Rôle
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rôle *',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<UserRole>(
              value: _selectedRole,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.cardColor,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              items: _availableRoles.map((role) {
                return DropdownMenuItem<UserRole>(
                  value: role,
                  child: Text(
                    role.displayName,
                    style: const TextStyle(fontSize: 16),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedRole = value);
                }
              },
              validator: (value) {
                if (value == null) {
                  return 'Veuillez sélectionner un rôle';
                }
                return null;
              },
              borderRadius: BorderRadius.circular(12),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Téléphone (optionnel)
        CustomTextField(
          controller: _phoneController,
          labelText: 'Téléphone (optionnel)',
          hintText: '+229 01 23 45 67',
          prefixIcon: const Icon(Icons.phone_outlined),
          validator: Validators.validatePhone,
          keyboardType: TextInputType.phone,
          maxLength: 20,
        ),

        const SizedBox(height: 20),

        // Département/Filière (optionnel)
        CustomTextField(
          controller: _departmentController,
          labelText: 'Département/Filière (optionnel)',
          hintText: 'Ex: Informatique, Gestion...',
          prefixIcon: const Icon(Icons.business_outlined),
          maxLength: 100,
        ),

        const SizedBox(height: 20),

        // Mot de passe
        CustomTextField(
          controller: _passwordController,
          labelText: 'Mot de passe',
          hintText: 'Au moins 6 caractères',
          prefixIcon: const Icon(Icons.lock_outline),
          obscureText: _obscurePassword,
          validator: Validators.validatePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
            onPressed: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
          ),
          maxLength: 50,
          autofillHints: const [AutofillHints.newPassword],
        ),

        const SizedBox(height: 20),

        // Confirmation mot de passe
        CustomTextField(
          controller: _confirmPasswordController,
          labelText: 'Confirmer le mot de passe',
          hintText: 'Retapez votre mot de passe',
          prefixIcon: const Icon(Icons.lock_reset_outlined),
          obscureText: _obscureConfirmPassword,
          validator: (value) => Validators.validateConfirmPassword(
            _passwordController.text,
            value,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscureConfirmPassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
            onPressed: () {
              setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
            },
          ),
          maxLength: 50,
          autofillHints: const [AutofillHints.newPassword],
        ),
      ],
    );
  }

  Widget _buildTermsSection() {
    return Column(
      children: [
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: _acceptTerms,
              onChanged: (value) {
                setState(() => _acceptTerms = value ?? false);
              },
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            Expanded(
              child: GestureDetector(
                onTap: _handleTermsPressed,
                child: RichText(
                  text: TextSpan(
                    text: 'J\'accepte les ',
                    style: const TextStyle(color: Colors.black87),
                    children: [
                      TextSpan(
                        text: 'conditions d\'utilisation',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: ' et la '),
                      TextSpan(
                        text: 'politique de confidentialité',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      child: CustomButton(
        text: 'Créer mon compte',
        onPressed: _isLoading || !_acceptTerms ? null : _handleRegister,
        isLoading: _isLoading,
        isFullWidth: true,
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Déjà un compte ? ',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
          ),
        ),
        TextButton(
          onPressed: _handleLogin,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Se connecter',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}