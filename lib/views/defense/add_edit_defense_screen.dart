import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/defense.dart';
import '../../models/student.dart';
import '../../models/room.dart';
import '../../providers/defense_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/room_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../utils/validators.dart';
import '../../constants/route_names.dart';

class AddEditDefenseScreen extends StatefulWidget {
  final Defense? defense;
  
  const AddEditDefenseScreen({
    Key? key,
    this.defense,
  }) : super(key: key);
  
  @override
  State<AddEditDefenseScreen> createState() => _AddEditDefenseScreenState();
}

class _AddEditDefenseScreenState extends State<AddEditDefenseScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _titleController = TextEditingController();
  final _durationController = TextEditingController(text: '60');
  final _notesController = TextEditingController();
  final _defenseTypeController = TextEditingController(text: 'Licence');
  
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  DefenseStatus _selectedStatus = DefenseStatus.scheduled;
  
  String? _selectedStudentId;
  String? _selectedRoomId;
  List<String> _selectedJuryIds = [];
  String? _selectedJuryPresidentId;
  
  bool _isLoading = false;
  bool _isLoadingRooms = false;
  bool _showAdvancedOptions = false;
  
  List<Student> _students = [];
  List<Room> _availableRooms = [];
  
  @override
  void initState() {
    super.initState();
    _initializeForm();
    _loadStudents();
  }
  
  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _notesController.dispose();
    _defenseTypeController.dispose();
    super.dispose();
  }
  
  void _initializeForm() {
    if (widget.defense != null) {
      // Pré-remplir les champs en mode édition
      _titleController.text = widget.defense!.thesisTitle;
      _selectedStudentId = widget.defense!.studentId;
      _selectedRoomId = widget.defense!.roomId;
      _selectedJuryIds = widget.defense!.juryIds ?? [];
      _selectedJuryPresidentId = widget.defense!.juryPresidentId;
      _durationController.text = widget.defense!.duration.toString();
      _defenseTypeController.text = widget.defense!.defenseType;
      _notesController.text = widget.defense!.remarks ?? '';
      _selectedStatus = widget.defense!.status;
      _selectedDate = widget.defense!.scheduledDate;
      _selectedTime = TimeOfDay.fromDateTime(widget.defense!.scheduledDate);
      
      // Charger les salles disponibles pour cette date
      if (_selectedDate != null && _selectedTime != null) {
        _loadAvailableRooms();
      }
    } else {
      // Valeurs par défaut pour une nouvelle soutenance
      _selectedDate = DateTime.now().add(const Duration(days: 7));
      _selectedTime = const TimeOfDay(hour: 14, minute: 0);
      _selectedStatus = DefenseStatus.scheduled;
    }
  }
  
  Future<void> _loadStudents() async {
    try {
      final studentProvider = context.read<StudentProvider>();
      await studentProvider.loadStudents(refresh: true);
      setState(() {
        _students = studentProvider.students;
      });
    } catch (e) {
      if (kDebugMode) {
        print('Erreur chargement étudiants: $e');
      }
    }
  }
  
  Future<void> _loadAvailableRooms() async {
    if (_selectedDate == null || _selectedTime == null) return;
    
    setState(() => _isLoadingRooms = true);
    
    try {
      final startTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );
      
      final duration = int.tryParse(_durationController.text) ?? 60;
      
      final roomProvider = context.read<RoomProvider>();
      final availableRooms = await roomProvider.getAvailableRooms(
        startTime: startTime,
        durationMinutes: duration,
        minCapacity: 10, // Capacité minimale par défaut
      );
      
      setState(() {
        _availableRooms = availableRooms;
        // Si la salle actuelle n'est pas dans les disponibles, la réinitialiser
        if (_selectedRoomId != null && 
            !availableRooms.any((room) => room.id == _selectedRoomId)) {
          _selectedRoomId = null;
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print('Erreur chargement salles disponibles: $e');
      }
    } finally {
      setState(() => _isLoadingRooms = false);
    }
  }
  
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      await _loadAvailableRooms();
    }
  }
  
  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 14, minute: 0),
    );
    
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
      await _loadAvailableRooms();
    }
  }
  
  String? _getStudentName(String? studentId) {
    if (studentId == null) return null;
    final student = _students.firstWhere(
      (s) => s.id == studentId,
      orElse: () => Student(
        id: '',
        firstName: '',
        lastName: '',
        email: '',
      ),
    );
    return student.fullName;
  }
  
  String? _getRoomName(String? roomId) {
    if (roomId == null) return null;
    final room = _availableRooms.firstWhere(
      (r) => r.id == roomId,
      orElse: () => Room(
        id: '',
        name: '',
        building: '',
        capacity: 0,
        type: RoomType.classroom,
        equipment: [],
        status: RoomStatus.available,
      ),
    );
    return room.fullName;
  }
  
  Future<void> _saveDefense() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _selectedTime == null) {
      _showError('Veuillez sélectionner une date et une heure');
      return;
    }
    if (_selectedStudentId == null) {
      _showError('Veuillez sélectionner un étudiant');
      return;
    }
    if (_selectedRoomId == null) {
      _showError('Veuillez sélectionner une salle');
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      // Combiner date et heure
      final scheduledDate = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );
      
      final defense = Defense(
        id: widget.defense?.id ?? '',
        thesisTitle: _titleController.text.trim(),
        scheduledDate: scheduledDate,
        studentId: _selectedStudentId,
        roomId: _selectedRoomId,
        juryIds: _selectedJuryIds.isNotEmpty ? _selectedJuryIds : null,
        juryPresidentId: _selectedJuryPresidentId,
        duration: int.tryParse(_durationController.text) ?? 60,
        defenseType: _defenseTypeController.text.trim(),
        remarks: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
        status: _selectedStatus,
        createdAt: widget.defense?.createdAt,
        updatedAt: DateTime.now(),
      );
      
      final provider = context.read<DefenseProvider>();
      final savedDefense = widget.defense == null
          ? await provider.addDefense(defense)
          : await provider.updateDefense(defense);
      
      if (savedDefense != null && context.mounted) {
        _showSuccess(widget.defense == null
            ? 'Soutenance ajoutée avec succès'
            : 'Soutenance modifiée avec succès');
        
        await Future.delayed(const Duration(milliseconds: 1500));
        
        if (context.mounted) {
          Navigator.pushReplacementNamed(
            context,
            RouteNames.defenseDetail,
            arguments: savedDefense.id,
          );
        }
      }
    } catch (e) {
      _showError('Erreur: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  
  void _showError(String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  
  void _showSuccess(String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.defense == null
            ? 'Ajouter une soutenance'
            : 'Modifier la soutenance',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre du mémoire
                CustomTextField(
                  controller: _titleController,
                  labelText: 'Titre du mémoire *',
                  hintText: 'Entrez le titre du mémoire',
                  prefixIcon: const Icon(Icons.title),
                  validator: (value) => Validators.validateRequired(
                    value,
                    'Le titre du mémoire',
                  ),
                  maxLength: 200,
                ),
                
                const SizedBox(height: 20),
                
                // Étudiant
                _buildStudentSelector(),
                
                const SizedBox(height: 20),
                
                // Date et heure
                _buildDateTimeSelector(),
                
                const SizedBox(height: 20),
                
                // Durée
                CustomTextField(
                  controller: _durationController,
                  labelText: 'Durée (minutes) *',
                  hintText: '60',
                  prefixIcon: const Icon(Icons.timer),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _loadAvailableRooms(),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'La durée est requise';
                    }
                    final duration = int.tryParse(value);
                    if (duration == null || duration < 15 || duration > 300) {
                      return 'Durée invalide (15-300 minutes)';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 20),
                
                // Salle
                _buildRoomSelector(),
                
                const SizedBox(height: 20),
                
                // Type de soutenance
                CustomTextField(
                  controller: _defenseTypeController,
                  labelText: 'Type de soutenance',
                  hintText: 'Licence, Master, Doctorat...',
                  prefixIcon: const Icon(Icons.school),
                ),
                
                const SizedBox(height: 20),
                
                // Options avancées
                _buildAdvancedOptions(),
                
                if (_showAdvancedOptions) ...[
                  const SizedBox(height: 20),
                  
                  // Statut
                  _buildStatusSelector(),
                  
                  const SizedBox(height: 20),
                  
                  // Notes
                  CustomTextField(
                    controller: _notesController,
                    labelText: 'Remarques',
                    hintText: 'Notes supplémentaires...',
                    prefixIcon: const Icon(Icons.notes),
                    maxLines: 3,
                  ),
                ],
                
                const SizedBox(height: 32),
                
                // Bouton de sauvegarde
                SizedBox(
                  width: double.infinity,
                  child: CustomButton(
                    text: widget.defense == null
                        ? 'Créer la soutenance'
                        : 'Mettre à jour',
                    onPressed: _isLoading ? null : _saveDefense,
                    isLoading: _isLoading,
                    isFullWidth: true,
                  ),
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildStudentSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Étudiant *',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _selectedStudentId,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Theme.of(context).cardColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            prefixIcon: const Icon(Icons.person),
          ),
          items: _students.map((student) {
            return DropdownMenuItem<String>(
              value: student.id,
              child: Text(
                '${student.fullName} (${student.studentNumber ?? student.levelDisplay})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() => _selectedStudentId = value);
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez sélectionner un étudiant';
            }
            return null;
          },
          borderRadius: BorderRadius.circular(12),
          hint: const Text('Sélectionnez un étudiant'),
        ),
      ],
    );
  }
  
  Widget _buildDateTimeSelector() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Date *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    prefixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedDate != null
                            ? DateFormat('dd/MM/yyyy').format(_selectedDate!)
                            : 'Sélectionner une date',
                        style: TextStyle(
                          color: _selectedDate != null
                              ? Theme.of(context).textTheme.bodyMedium?.color
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            Expanded(
              child: InkWell(
                onTap: _selectTime,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Heure *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    prefixIcon: const Icon(Icons.access_time),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedTime != null
                            ? _selectedTime!.format(context)
                            : 'Sélectionner une heure',
                        style: TextStyle(
                          color: _selectedTime != null
                              ? Theme.of(context).textTheme.bodyMedium?.color
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_selectedDate != null && _selectedTime != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Date complète: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime(
                _selectedDate!.year,
                _selectedDate!.month,
                _selectedDate!.day,
                _selectedTime!.hour,
                _selectedTime!.minute,
              ))}',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
              ),
            ),
          ),
      ],
    );
  }
  
  Widget _buildRoomSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Salle *',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            if (_isLoadingRooms)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: SizedBox(
                  height: 12,
                  width: 12,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (_availableRooms.isEmpty && !_isLoadingRooms)
          Text(
            'Aucune salle disponible pour cette date/heure',
            style: TextStyle(
              color: Colors.orange[700],
              fontSize: 12,
            ),
          ),
        DropdownButtonFormField<String>(
          value: _selectedRoomId,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Theme.of(context).cardColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            prefixIcon: const Icon(Icons.meeting_room),
          ),
          items: _availableRooms.map((room) {
            return DropdownMenuItem<String>(
              value: room.id,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(room.fullName),
                  Text(
                    '${room.capacity} places • ${room.equipmentText}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() => _selectedRoomId = value);
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez sélectionner une salle';
            }
            return null;
          },
          borderRadius: BorderRadius.circular(12),
          hint: const Text('Sélectionnez une salle'),
          disabledHint: const Text('Chargement des salles...'),
        ),
      ],
    );
  }
  
  Widget _buildAdvancedOptions() {
    return ExpansionTile(
      title: const Text('Options avancées'),
      leading: const Icon(Icons.settings),
      initiallyExpanded: _showAdvancedOptions,
      onExpansionChanged: (expanded) {
        setState(() => _showAdvancedOptions = expanded);
      },
      children: [
        // Vous pourriez ajouter ici la sélection des membres du jury
        // et d'autres options avancées
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Options de configuration avancée',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildStatusSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Statut',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<DefenseStatus>(
          value: _selectedStatus,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Theme.of(context).cardColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            prefixIcon: const Icon(Icons.status),
          ),
          items: DefenseStatus.values.map((status) {
            return DropdownMenuItem<DefenseStatus>(
              value: status,
              child: Text(status.displayName),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedStatus = value);
            }
          },
          borderRadius: BorderRadius.circular(12),
        ),
      ],
    );
  }
}