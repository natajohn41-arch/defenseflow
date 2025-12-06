import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/student.dart';
import '../../models/professor.dart';
import '../../providers/student_provider.dart';
import '../../providers/professor_provider.dart';
import '../../utils/validators.dart';
import '../../utils/date_formatters.dart';
import '../../widgets/common/custom_app_bar.dart';

class AddEditStudentScreen extends StatefulWidget {
  final Student? student;
  
  const AddEditStudentScreen({
    super.key,
    this.student,
  });
  
  @override
  State<AddEditStudentScreen> createState() => _AddEditStudentScreenState();
}

class _AddEditStudentScreenState extends State<AddEditStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _studentNumberController = TextEditingController();
  final _programController = TextEditingController();
  final _levelController = TextEditingController();
  final _promotionYearController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _addressController = TextEditingController();
  final _cinController = TextEditingController();
  final _registrationDateController = TextEditingController();
  
  bool _isLoading = false;
  String? _selectedSupervisorId;
  DateTime? _birthDate;
  DateTime? _registrationDate;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  
  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }
  
  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _studentNumberController.dispose();
    _programController.dispose();
    _levelController.dispose();
    _promotionYearController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    _addressController.dispose();
    _cinController.dispose();
    _registrationDateController.dispose();
    _searchController.dispose();
    super.dispose();
  }
  
  Future<void> _loadInitialData() async {
    // Charger les professeurs pour les superviseurs
    final professorProvider = Provider.of<ProfessorProvider>(context, listen: false);
    await professorProvider.loadProfessors();
    
    // Pré-remplir les champs si on est en mode édition
    if (widget.student != null) {
      _firstNameController.text = widget.student!.firstName;
      _lastNameController.text = widget.student!.lastName;
      _emailController.text = widget.student!.email;
      _studentNumberController.text = widget.student!.studentNumber ?? '';
      _programController.text = widget.student!.program ?? '';
      _levelController.text = widget.student!.level ?? '';
      _promotionYearController.text = widget.student!.promotionYear?.toString() ?? '';
      _phoneController.text = widget.student!.phone ?? '';
      _addressController.text = widget.student!.address ?? '';
      _cinController.text = widget.student!.cin ?? '';
      _selectedSupervisorId = widget.student!.supervisorId;
      
      if (widget.student!.birthDate != null) {
        _birthDate = widget.student!.birthDate;
        _birthDateController.text = DateFormatters.formatDate(widget.student!.birthDate!);
      }
      
      if (widget.student!.registrationDate != null) {
        _registrationDate = widget.student!.registrationDate;
        _registrationDateController.text = DateFormatters.formatDate(widget.student!.registrationDate!);
      }
    } else {
      // Valeurs par défaut pour le développement
      _promotionYearController.text = DateTime.now().year.toString();
      _registrationDateController.text = DateFormatters.formatDate(DateTime.now());
      _registrationDate = DateTime.now();
    }
  }
  
  Future<void> _selectDate({
    required BuildContext context,
    required DateTime? initialDate,
    required Function(DateTime) onDateSelected,
    required TextEditingController controller,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: firstDate ?? DateTime(1900),
      lastDate: lastDate ?? DateTime(2100),
      locale: const Locale('fr', 'FR'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.green,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (pickedDate != null) {
      onDateSelected(pickedDate);
      controller.text = DateFormatters.formatDate(pickedDate);
    }
  }
  
  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final student = Student(
        id: widget.student?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        studentNumber: _studentNumberController.text.trim(),
        phone: _phoneController.text.trim().isNotEmpty 
            ? _phoneController.text.trim() 
            : null,
        program: _programController.text.trim(),
        level: _levelController.text.trim().isNotEmpty
            ? _levelController.text.trim()
            : null,
        promotionYear: int.tryParse(_promotionYearController.text.trim()),
        birthDate: _birthDate,
        address: _addressController.text.trim().isNotEmpty
            ? _addressController.text.trim()
            : null,
        cin: _cinController.text.trim().isNotEmpty
            ? _cinController.text.trim()
            : null,
        supervisorId: _selectedSupervisorId,
        registrationDate: _registrationDate,
        profilePictureUrl: widget.student?.profilePictureUrl,
        thesisId: widget.student?.thesisId,
        averageGrade: widget.student?.averageGrade,
        status: widget.student?.status ?? StudentStatus.active,
        createdAt: widget.student?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      final provider = Provider.of<StudentProvider>(context, listen: false);
      final success = widget.student == null
          ? await provider.addStudent(student)
          : await provider.updateStudent(student);
      
      if (success && context.mounted) {
        Navigator.pop(context, student);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.student == null
                  ? 'Étudiant ajouté avec succès'
                  : 'Étudiant modifié avec succès',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de l\'enregistrement'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  
  Future<void> _showSupervisorDialog() async {
    final professorProvider = Provider.of<ProfessorProvider>(context, listen: false);
    final professors = professorProvider.professors;
    
    if (professors.isEmpty) {
      await professorProvider.loadProfessors();
    }
    
    final result = await showDialog<String?>(
      context: context,
      builder: (context) => SupervisorDialog(
        professors: professors,
        selectedId: _selectedSupervisorId,
        searchQuery: _searchQuery,
        onSearchChanged: (query) {
          setState(() => _searchQuery = query);
        },
      ),
    );
    
    if (result != null && mounted) {
      setState(() => _selectedSupervisorId = result);
    }
  }
  
  String? _getSupervisorName() {
    if (_selectedSupervisorId == null) return null;
    
    final professorProvider = Provider.of<ProfessorProvider>(context, listen: true);
    final professor = professorProvider.getProfessorById(_selectedSupervisorId!);
    
    return professor?.fullName;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.student == null
            ? 'Ajouter un étudiant'
            : 'Modifier l\'étudiant',
        showBackButton: true,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Informations personnelles
                _buildSection(
                  title: 'Informations personnelles',
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _firstNameController,
                            label: 'Prénom *',
                            hint: 'Jean',
                            validator: Validators.validateName,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            controller: _lastNameController,
                            label: 'Nom *',
                            hint: 'Dupont',
                            validator: Validators.validateName,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _cinController,
                            label: 'CIN/CNI',
                            hint: 'Numéro de pièce d\'identité',
                            keyboardType: TextInputType.text,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            controller: _birthDateController,
                            label: 'Date de naissance',
                            hint: 'JJ/MM/AAAA',
                            readOnly: true,
                            onTap: () => _selectDate(
                              context: context,
                              initialDate: _birthDate,
                              onDateSelected: (date) {
                                setState(() => _birthDate = date);
                              },
                              controller: _birthDateController,
                              lastDate: DateTime.now(),
                            ),
                            suffixIcon: const Icon(Icons.calendar_today),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    _buildTextField(
                      controller: _emailController,
                      label: 'Email *',
                      hint: 'jean.dupont@universite.fr',
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.validateEmail,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _phoneController,
                            label: 'Téléphone',
                            hint: '+229 01 02 03 04',
                            keyboardType: TextInputType.phone,
                            validator: Validators.validatePhone,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            controller: _registrationDateController,
                            label: 'Date d\'inscription',
                            hint: 'JJ/MM/AAAA',
                            readOnly: true,
                            onTap: () => _selectDate(
                              context: context,
                              initialDate: _registrationDate,
                              onDateSelected: (date) {
                                setState(() => _registrationDate = date);
                              },
                              controller: _registrationDateController,
                            ),
                            suffixIcon: const Icon(Icons.calendar_today),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    _buildTextField(
                      controller: _addressController,
                      label: 'Adresse',
                      hint: 'Adresse complète',
                      maxLines: 2,
                      keyboardType: TextInputType.streetAddress,
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Informations académiques
                _buildSection(
                  title: 'Informations académiques',
                  children: [
                    _buildTextField(
                      controller: _studentNumberController,
                      label: 'Numéro étudiant *',
                      hint: 'ETU001',
                      validator: Validators.validateStudentNumber,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    _buildTextField(
                      controller: _programController,
                      label: 'Programme/Filière *',
                      hint: 'Master Informatique',
                      validator: (value) => Validators.validateRequired(
                        value,
                        fieldName: 'Le programme',
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _levelController,
                            label: 'Niveau',
                            hint: 'Licence 3, Master 2...',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            controller: _promotionYearController,
                            label: 'Année de promotion',
                            hint: '2024',
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) return null;
                              final year = int.tryParse(value);
                              if (year == null || year < 2000 || year > 2100) {
                                return 'Année invalide (2000-2100)';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Sélection du superviseur
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Encadrant',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _showSupervisorDialog,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.white,
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.person, color: Colors.grey),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _getSupervisorName() ?? 'Sélectionner un encadrant',
                                    style: TextStyle(
                                      color: _selectedSupervisorId != null
                                          ? Colors.black87
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down, color: Colors.grey),
                              ],
                            ),
                          ),
                        ),
                        if (_selectedSupervisorId != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: InkWell(
                              onTap: () {
                                setState(() => _selectedSupervisorId = null);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red[50],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.close, size: 14, color: Colors.red),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Retirer l\'encadrant',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.red[700],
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
                ),
                
                const SizedBox(height: 32),
                
                // Bouton de sauvegarde
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveStudent,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 2,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            widget.student == null
                                ? 'Ajouter l\'étudiant'
                                : 'Mettre à jour',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Note
                _buildInfoCard(
                  icon: Icons.info,
                  message: 'Les champs marqués d\'un * sont obligatoires.',
                  color: Colors.blue[50],
                  textColor: Colors.blue[700],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        
        const SizedBox(height: 16),
        
        ...children,
      ],
    );
  }
  
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscureText = false,
    bool readOnly = false,
    int maxLines = 1,
    Widget? suffixIcon,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
        
        const SizedBox(height: 8),
        
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.green),
            ),
            filled: true,
            fillColor: readOnly ? Colors.grey[50] : Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            suffixIcon: suffixIcon,
          ),
          validator: validator,
          keyboardType: keyboardType,
          obscureText: obscureText,
          readOnly: readOnly,
          maxLines: maxLines,
          onTap: onTap,
        ),
      ],
    );
  }
  
  Widget _buildInfoCard({
    required IconData icon,
    required String message,
    Color? color,
    Color? textColor,
  }) {
    return Card(
      color: color ?? Colors.grey[50],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: textColor ?? Colors.grey),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 12,
                  color: textColor ?? Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Dialog pour sélectionner un superviseur
class SupervisorDialog extends StatefulWidget {
  final List<Professor> professors;
  final String? selectedId;
  final String searchQuery;
  final Function(String) onSearchChanged;
  
  const SupervisorDialog({
    super.key,
    required this.professors,
    this.selectedId,
    required this.searchQuery,
    required this.onSearchChanged,
  });
  
  @override
  State<SupervisorDialog> createState() => _SupervisorDialogState();
}

class _SupervisorDialogState extends State<SupervisorDialog> {
  late String _searchQuery;
  final TextEditingController _searchController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _searchQuery = widget.searchQuery;
    _searchController.text = widget.searchQuery;
  }
  
  List<Professor> get _filteredProfessors {
    if (_searchQuery.isEmpty) return widget.professors;
    
    return widget.professors.where((professor) {
      final name = professor.fullName.toLowerCase();
      final email = professor.email.toLowerCase();
      final search = _searchQuery.toLowerCase();
      return name.contains(search) || email.contains(search);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sélectionner un encadrant',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                  widget.onSearchChanged(value);
                },
                decoration: InputDecoration(
                  hintText: 'Rechercher un encadrant...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            if (_filteredProfessors.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const Icon(Icons.person_search, size: 60, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text(
                      'Aucun encadrant trouvé',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      const Text(
                        'Essayez avec d\'autres termes de recherche',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
            
            if (_filteredProfessors.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filteredProfessors.length,
                  itemBuilder: (context, index) {
                    final professor = _filteredProfessors[index];
                    final isSelected = widget.selectedId == professor.id;
                    
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isSelected ? Colors.green : Colors.grey[200],
                        child: Text(
                          professor.firstName.substring(0, 1),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey,
                          ),
                        ),
                      ),
                      title: Text(professor.fullName),
                      subtitle: Text(professor.email),
                      trailing: isSelected
                          ? const Icon(Icons.check, color: Colors.green)
                          : null,
                      onTap: () => Navigator.pop(context, professor.id),
                      tileColor: isSelected
                          ? Colors.green[50]
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    );
                  },
                ),
              ),
            
            const SizedBox(height: 16),
            
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, null),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Aucun encadrant'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}