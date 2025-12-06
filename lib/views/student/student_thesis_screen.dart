import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../models/student.dart';
import '../../models/thesis.dart';
import '../../providers/thesis_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/thesis/thesis_status_chip.dart';
import '../../utils/validators.dart';
import '../../utils/date_formatters.dart';

class StudentThesisScreen extends StatefulWidget {
  final Student student;
  
  const StudentThesisScreen({
    super.key,
    required this.student,
  });
  
  @override
  State<StudentThesisScreen> createState() => _StudentThesisScreenState();
}

class _StudentThesisScreenState extends State<StudentThesisScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _abstractController = TextEditingController();
  final _keywordsController = TextEditingController();
  
  bool _isLoading = false;
  ThesisStatus _selectedStatus = ThesisStatus.draft;
  File? _thesisFile;
  DateTime? _submissionDate;
  DateTime? _defenseDate;
  String? _selectedSupervisorId;
  
  @override
  void initState() {
    super.initState();
    _loadExistingThesis();
  }
  
  @override
  void dispose() {
    _titleController.dispose();
    _abstractController.dispose();
    _keywordsController.dispose();
    super.dispose();
  }
  
  Future<void> _loadExistingThesis() async {
    final thesisProvider = Provider.of<ThesisProvider>(context, listen: false);
    final existingThesis = thesisProvider.getThesisByStudentId(widget.student.id);
    
    if (existingThesis != null) {
      setState(() {
        _titleController.text = existingThesis.title;
        _abstractController.text = existingThesis.abstract ?? '';
        _keywordsController.text = existingThesis.keywords?.join(', ') ?? '';
        _selectedStatus = existingThesis.status;
        _submissionDate = existingThesis.submittedAt;
        _defenseDate = existingThesis.defenseDate;
        _selectedSupervisorId = existingThesis.supervisorId;
      });
    }
  }
  
  Future<void> _pickThesisFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
        allowMultiple: false,
      );
      
      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        final sizeInMB = file.lengthSync() / (1024 * 1024);
        
        if (sizeInMB > 50) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Le fichier ne doit pas dépasser 50MB'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
        
        setState(() {
          _thesisFile = file;
        });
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
    }
  }
  
  Future<void> _selectDate({
    required BuildContext context,
    required DateTime? initialDate,
    required Function(DateTime) onDateSelected,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: firstDate ?? DateTime(2000),
      lastDate: lastDate ?? DateTime(2100),
      locale: const Locale('fr', 'FR'),
    );
    
    if (pickedDate != null) {
      onDateSelected(pickedDate);
    }
  }
  
  Future<void> _saveThesis() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final thesisProvider = Provider.of<ThesisProvider>(context, listen: false);
      
      final thesis = Thesis(
        id: thesisProvider.getThesisByStudentId(widget.student.id)?.id ?? 
            DateTime.now().millisecondsSinceEpoch.toString(),
        studentId: widget.student.id,
        title: _titleController.text.trim(),
        abstract: _abstractController.text.trim().isNotEmpty
            ? _abstractController.text.trim()
            : null,
        keywords: _keywordsController.text.trim().isNotEmpty
            ? _keywordsController.text.trim().split(',').map((e) => e.trim()).toList()
            : null,
        status: _selectedStatus,
        supervisorId: _selectedSupervisorId,
        submittedAt: _submissionDate,
        defenseDate: _defenseDate,
        filePath: _thesisFile?.path,
        grade: null,
        juryIds: const [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      final success = thesisProvider.getThesisByStudentId(widget.student.id) == null
          ? await thesisProvider.addThesis(thesis, _thesisFile)
          : await thesisProvider.updateThesis(thesis, _thesisFile);
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mémoire sauvegardé avec succès'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        
        // Attendre un peu avant de retourner
        await Future.delayed(const Duration(milliseconds: 500));
        
        if (mounted) {
          Navigator.pop(context);
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la sauvegarde'),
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
  
  void _showDeleteDialog() {
    final thesisProvider = Provider.of<ThesisProvider>(context, listen: false);
    final existingThesis = thesisProvider.getThesisByStudentId(widget.student.id);
    
    if (existingThesis == null) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le mémoire'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce mémoire ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await thesisProvider.deleteThesis(existingThesis.id);
              
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Mémoire supprimé avec succès'),
                    backgroundColor: Colors.green,
                  ),
                );
                Navigator.pop(context);
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final thesisProvider = Provider.of<ThesisProvider>(context);
    final existingThesis = thesisProvider.getThesisByStudentId(widget.student.id);
    
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Mémoire de l\'étudiant',
        actions: [
          if (existingThesis != null)
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Supprimer',
              onPressed: _showDeleteDialog,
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
              // Informations étudiant
              _buildStudentCard(),
              
              const SizedBox(height: 24),
              
              // Titre du mémoire
              CustomTextField(
                controller: _titleController,
                labelText: 'Titre du mémoire *',
                hintText: 'Entrez le titre du mémoire',
                maxLines: 2,
                validator: (value) => Validators.validateRequired(
                  value,
                  fieldName: 'Le titre',
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Résumé
              CustomTextField(
                controller: _abstractController,
                labelText: 'Résumé (Abstract)',
                hintText: 'Entrez le résumé du mémoire',
                maxLines: 5,
              ),
              
              const SizedBox(height: 16),
              
              // Mots-clés
              CustomTextField(
                controller: _keywordsController,
                labelText: 'Mots-clés',
                hintText: 'Séparés par des virgules (ex: IA, Machine Learning, Deep Learning)',
              ),
              
              const SizedBox(height: 16),
              
              // Statut
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Statut du mémoire',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ThesisStatus.values.map((status) {
                      return ChoiceChip(
                        label: Text(_getStatusText(status)),
                        selected: _selectedStatus == status,
                        onSelected: (selected) {
                          setState(() => _selectedStatus = status);
                        },
                        selectedColor: _getStatusColor(status),
                        labelStyle: TextStyle(
                          color: _selectedStatus == status ? Colors.white : Colors.black87,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Upload du fichier
              _buildFileUploadSection(),
              
              const SizedBox(height: 24),
              
              // Dates importantes
              _buildDatesSection(),
              
              const SizedBox(height: 32),
              
              // Boutons
              Column(
                children: [
                  CustomButton(
                    text: existingThesis == null ? 'Ajouter le mémoire' : 'Mettre à jour',
                    onPressed: _isLoading ? null : _saveThesis,
                    isLoading: _isLoading,
                    isFullWidth: true,
                  ),
                  
                  const SizedBox(height: 12),
                  
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('Annuler'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildStudentCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue[100],
              child: Text(
                widget.student.firstName.substring(0, 1),
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.student.fullName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  
                  const SizedBox(height: 4),
                  
                  Text(
                    widget.student.studentNumber ?? 'N/A',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                  
                  const SizedBox(height: 4),
                  
                  Text(
                    widget.student.program ?? 'Non spécifié',
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildFileUploadSection() {
    final fileSize = _thesisFile != null 
        ? '${(_thesisFile!.lengthSync() / (1024 * 1024)).toStringAsFixed(2)} MB'
        : '';
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fichier du mémoire',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        
        const SizedBox(height: 8),
        
        if (_thesisFile != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.insert_drive_file, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _thesisFile!.path.split('/').last,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          fileSize,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() => _thesisFile = null);
                    },
                  ),
                ],
              ),
            ),
          ),
        
        const SizedBox(height: 8),
        
        OutlinedButton.icon(
          onPressed: _pickThesisFile,
          icon: const Icon(Icons.upload_file),
          label: Text(_thesisFile == null ? 'Téléverser le fichier' : 'Changer le fichier'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
          ),
        ),
        
        const SizedBox(height: 8),
        
        const Text(
          'Formats acceptés: PDF, DOC, DOCX (max 50MB)',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
  
  Widget _buildDatesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dates importantes',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        
        const SizedBox(height: 16),
        
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Date de soumission
                ListTile(
                  leading: const Icon(Icons.upload, color: Colors.blue),
                  title: const Text('Date de soumission'),
                  subtitle: Text(
                    _submissionDate != null
                        ? DateFormatters.formatDate(_submissionDate!)
                        : 'Non définie',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(
                      context: context,
                      initialDate: _submissionDate,
                      onDateSelected: (date) {
                        setState(() => _submissionDate = date);
                      },
                    ),
                  ),
                ),
                
                const Divider(),
                
                // Date de soutenance
                ListTile(
                  leading: const Icon(Icons.schedule, color: Colors.green),
                  title: const Text('Date de soutenance'),
                  subtitle: Text(
                    _defenseDate != null
                        ? DateFormatters.formatDate(_defenseDate!)
                        : 'Non planifiée',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(
                      context: context,
                      initialDate: _defenseDate,
                      onDateSelected: (date) {
                        setState(() => _defenseDate = date);
                      },
                      firstDate: DateTime.now(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  String _getStatusText(ThesisStatus status) {
    switch (status) {
      case ThesisStatus.draft: return 'Brouillon';
      case ThesisStatus.submitted: return 'Soumis';
      case ThesisStatus.validated: return 'Validé';
      case ThesisStatus.rejected: return 'Rejeté';
      case ThesisStatus.defended: return 'Soutenu';
      case ThesisStatus.corrected: return 'Corrigé';
      case ThesisStatus.archived: return 'Archivé';
    }
  }
  
  Color _getStatusColor(ThesisStatus status) {
    switch (status) {
      case ThesisStatus.draft: return Colors.grey;
      case ThesisStatus.submitted: return Colors.orange;
      case ThesisStatus.validated: return Colors.green;
      case ThesisStatus.rejected: return Colors.red;
      case ThesisStatus.defended: return Colors.purple;
      case ThesisStatus.corrected: return Colors.blue;
      case ThesisStatus.archived: return Colors.brown;
    }
  }
}