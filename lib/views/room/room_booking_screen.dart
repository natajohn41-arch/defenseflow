import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/room.dart';
import '../../models/defense.dart';
import '../../providers/room_provider.dart';
import '../../providers/defense_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/custom_card.dart';
import '../../widgets/common/custom_button.dart';
import '../../utils/date_formatters.dart';
import '../../utils/validators.dart';
import '../../constants/route_names.dart';

class RoomBookingScreen extends StatefulWidget {
  final DateTime? initialDate;
  final String? defenseId;

  const RoomBookingScreen({
    Key? key,
    this.initialDate,
    this.defenseId,
  }) : super(key: key);

  @override
  State<RoomBookingScreen> createState() => _RoomBookingScreenState();
}

class _RoomBookingScreenState extends State<RoomBookingScreen> {
  String? _selectedRoomId;
  Room? _selectedRoom;
  DateTime? _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  final _purposeController = TextEditingController();
  final _eventTitleController = TextEditingController();

  bool _isLoading = false;
  bool _isCheckingAvailability = false;
  bool _availabilityConfirmed = false;

  List<Room> _availableRooms = [];

  @override
  void initState() {
    super.initState();
    _initializeForm();
    _loadAvailableRooms();
  }

  @override
  void dispose() {
    _purposeController.dispose();
    _eventTitleController.dispose();
    super.dispose();
  }

  void _initializeForm() {
    // Initialiser avec la date passée en paramètre ou aujourd'hui
    _selectedDate = widget.initialDate ?? DateTime.now();
    
    // Initialiser les heures par défaut (9h-10h)
    _startTime = const TimeOfDay(hour: 9, minute: 0);
    _endTime = const TimeOfDay(hour: 10, minute: 0);
    
    // Si une soutenance est fournie, charger ses informations
    if (widget.defenseId != null) {
      _loadDefenseInfo();
    }
  }

  Future<void> _loadDefenseInfo() async {
    try {
      final defenseProvider = context.read<DefenseProvider>();
      final defense = defenseProvider.getDefenseById(widget.defenseId!);
      
      if (defense != null) {
        setState(() {
          _selectedDate = defense.scheduledDate;
          _startTime = TimeOfDay.fromDateTime(defense.scheduledDate);
          _endTime = TimeOfDay.fromDateTime(
            defense.scheduledDate.add(Duration(minutes: defense.duration))
          );
          _eventTitleController.text = defense.thesisTitle;
          _purposeController.text = 'Soutenance: ${defense.thesisTitle}';
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erreur chargement info soutenance: $e');
      }
    }
  }

  Future<void> _loadAvailableRooms() async {
    if (_selectedDate == null || _startTime == null || _endTime == null) {
      return;
    }

    setState(() => _isCheckingAvailability = true);

    try {
      final roomProvider = context.read<RoomProvider>();
      
      final startDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _startTime!.hour,
        _startTime!.minute,
      );
      
      final endDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _endTime!.hour,
        _endTime!.minute,
      );
      
      final durationMinutes = endDateTime.difference(startDateTime).inMinutes;
      
      _availableRooms = await roomProvider.getAvailableRooms(
        startTime: startDateTime,
        durationMinutes: durationMinutes,
        minCapacity: 10, // Capacité minimale par défaut
      );
      
      // Si une salle était déjà sélectionnée mais n'est plus disponible, la désélectionner
      if (_selectedRoomId != null && 
          !_availableRooms.any((room) => room.id == _selectedRoomId)) {
        setState(() {
          _selectedRoomId = null;
          _selectedRoom = null;
          _availabilityConfirmed = false;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erreur chargement salles disponibles: $e');
      }
    } finally {
      setState(() => _isCheckingAvailability = false);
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
        _availabilityConfirmed = false;
      });
      await _loadAvailableRooms();
    }
  }

  Future<void> _selectStartTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _startTime ?? const TimeOfDay(hour: 9, minute: 0),
    );

    if (picked != null && picked != _startTime) {
      setState(() {
        _startTime = picked;
        _availabilityConfirmed = false;
      });
      
      // Ajuster l'heure de fin si elle devient avant l'heure de début
      if (_endTime != null && _isTimeBefore(picked, _endTime!)) {
        setState(() {
          _endTime = TimeOfDay(hour: picked.hour + 1, minute: picked.minute);
        });
      }
      
      await _loadAvailableRooms();
    }
  }

  Future<void> _selectEndTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _endTime ?? const TimeOfDay(hour: 10, minute: 0),
    );

    if (picked != null && picked != _endTime) {
      setState(() {
        _endTime = picked;
        _availabilityConfirmed = false;
      });
      await _loadAvailableRooms();
    }
  }

  bool _isTimeBefore(TimeOfDay a, TimeOfDay b) {
    return a.hour < b.hour || (a.hour == b.hour && a.minute < b.minute);
  }

  Future<void> _checkRoomAvailability(Room room) async {
    if (_selectedDate == null || _startTime == null || _endTime == null) {
      return;
    }

    setState(() => _isCheckingAvailability = true);

    try {
      final roomProvider = context.read<RoomProvider>();
      
      final startDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _startTime!.hour,
        _startTime!.minute,
      );
      
      final endDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _endTime!.hour,
        _endTime!.minute,
      );
      
      final isAvailable = await roomProvider.checkRoomAvailability(
        roomId: room.id,
        startTime: startDateTime,
        endTime: endDateTime,
      );
      
      if (isAvailable && mounted) {
        setState(() {
          _selectedRoomId = room.id;
          _selectedRoom = room;
          _availabilityConfirmed = true;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${room.fullName} est disponible'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${room.fullName} n\'est pas disponible'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur vérification disponibilité: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      setState(() => _isCheckingAvailability = false);
    }
  }

  Future<void> _bookRoom() async {
    // Validation
    if (_selectedRoom == null) {
      _showError('Veuillez sélectionner une salle');
      return;
    }
    
    if (_selectedDate == null) {
      _showError('Veuillez sélectionner une date');
      return;
    }
    
    if (_startTime == null || _endTime == null) {
      _showError('Veuillez sélectionner les horaires');
      return;
    }
    
    if (!_availabilityConfirmed) {
      _showError('Veuillez vérifier la disponibilité de la salle');
      return;
    }
    
    if (_eventTitleController.text.isEmpty) {
      _showError('Veuillez spécifier un titre pour l\'événement');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final startDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _startTime!.hour,
        _startTime!.minute,
      );
      
      final endDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _endTime!.hour,
        _endTime!.minute,
      );

      // Si c'est pour une soutenance existante, mettre à jour la soutenance
      if (widget.defenseId != null) {
        final defenseProvider = context.read<DefenseProvider>();
        final defense = defenseProvider.getDefenseById(widget.defenseId!);
        
        if (defense != null) {
          final updatedDefense = defense.copyWith(
            roomId: _selectedRoom!.id,
            scheduledDate: startDateTime,
            duration: endDateTime.difference(startDateTime).inMinutes,
          );
          
          await defenseProvider.updateDefense(updatedDefense);
        }
      } else {
        // Ici, vous créeriez une nouvelle réservation
        // Pour l'instant, on simule
        await Future.delayed(const Duration(seconds: 1));
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.defenseId != null
                  ? 'Salle attribuée à la soutenance'
                  : 'Salle réservée avec succès',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        await Future.delayed(const Duration(milliseconds: 1500));
        
        if (widget.defenseId != null) {
          Navigator.pushReplacementNamed(
            context,
            RouteNames.defenseDetail,
            arguments: widget.defenseId,
          );
        } else {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      _showError('Erreur lors de la réservation: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.defenseId != null
            ? 'Attribuer une salle'
            : 'Réservation de salle',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titre de l'événement
              TextFormField(
                controller: _eventTitleController,
                decoration: InputDecoration(
                  labelText: 'Titre de l\'événement *',
                  hintText: 'Ex: Soutenance de Master, Réunion départementale...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: theme.cardColor,
                  prefixIcon: const Icon(Icons.title),
                ),
                maxLength: 100,
                validator: (value) => Validators.validateRequired(value, 'Le titre'),
              ),
              
              const SizedBox(height: 20),
              
              // Date
              _buildDateSelector(theme),
              
              const SizedBox(height: 20),
              
              // Heures
              _buildTimeSelectors(theme),
              
              const SizedBox(height: 20),
              
              // Affichage de la durée
              if (_startTime != null && _endTime != null)
                _buildDurationCard(),
              
              const SizedBox(height: 20),
              
              // Salles disponibles
              _buildRoomsSelector(theme),
              
              const SizedBox(height: 20),
              
              // Motif
              TextFormField(
                controller: _purposeController,
                decoration: InputDecoration(
                  labelText: 'Description détaillée',
                  hintText: 'Description de l\'événement, participants, besoins spécifiques...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: theme.cardColor,
                  prefixIcon: const Icon(Icons.description),
                ),
                maxLines: 3,
                maxLength: 500,
              ),
              
              const SizedBox(height: 32),
              
              // Informations importantes
              _buildImportantInfo(),
              
              const SizedBox(height: 32),
              
              // Bouton de réservation
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: widget.defenseId != null
                      ? 'Attribuer la salle'
                      : 'Confirmer la réservation',
                  onPressed: _isLoading ? null : _bookRoom,
                  isLoading: _isLoading,
                  isFullWidth: true,
                  icon: Icons.meeting_room,
                ),
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector(ThemeData theme) {
    return InkWell(
      onTap: _selectDate,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Date *',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: theme.cardColor,
          prefixIcon: const Icon(Icons.calendar_today),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedDate != null
                  ? DateFormat('EEEE d MMMM yyyy', 'fr').format(_selectedDate!)
                  : 'Sélectionner une date',
              style: TextStyle(
                color: _selectedDate != null
                    ? theme.textTheme.bodyMedium?.color
                    : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSelectors(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: _selectStartTime,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Heure début *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.cardColor,
                prefixIcon: const Icon(Icons.access_time),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _startTime != null
                        ? _startTime!.format(context)
                        : 'Sélectionner',
                    style: TextStyle(
                      color: _startTime != null
                          ? theme.textTheme.bodyMedium?.color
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
            onTap: _selectEndTime,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Heure fin *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.cardColor,
                prefixIcon: const Icon(Icons.timer_outlined),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _endTime != null
                        ? _endTime!.format(context)
                        : 'Sélectionner',
                    style: TextStyle(
                      color: _endTime != null
                          ? theme.textTheme.bodyMedium?.color
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDurationCard() {
    final duration = _calculateDuration();
    final startDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _startTime!.hour,
      _startTime!.minute,
    );
    
    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                const Text(
                  'Durée',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  duration,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            Column(
              children: [
                const Text(
                  'Plage horaire',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  '${_startTime!.format(context)} - ${_endTime!.format(context)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Column(
              children: [
                const Text(
                  'Date',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  DateFormat('dd/MM').format(startDateTime),
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomsSelector(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Salles disponibles *',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            if (_isCheckingAvailability)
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
        
        if (_availableRooms.isEmpty && !_isCheckingAvailability)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Aucune salle disponible pour cette plage horaire',
              style: TextStyle(
                color: Colors.orange[700],
                fontSize: 12,
              ),
            ),
          ),
        
        ..._availableRooms.map((room) {
          final isSelected = _selectedRoomId == room.id;
          
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: CustomCard(
              onTap: () => _checkRoomAvailability(room),
              color: isSelected
                  ? room.status.color.withOpacity(0.1)
                  : null,
              borderColor: isSelected ? room.status.color : null,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      room.type.icon,
                      color: isSelected ? room.status.color : Colors.grey,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            room.fullName,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: isSelected ? room.status.color : null,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Chip(
                                label: Text(room.capacityText),
                                backgroundColor: Colors.blue.shade50,
                                labelStyle: const TextStyle(fontSize: 10),
                                visualDensity: VisualDensity.compact,
                              ),
                              const SizedBox(width: 4),
                              ...room.equipment.take(2).map((equipment) {
                                return Chip(
                                  label: Text(equipment),
                                  backgroundColor: Colors.grey.shade100,
                                  labelStyle: const TextStyle(fontSize: 10),
                                  visualDensity: VisualDensity.compact,
                                );
                              }).toList(),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isSelected && _availabilityConfirmed)
                      const Icon(Icons.check_circle, color: Colors.green),
                    if (!isSelected)
                      IconButton(
                        icon: const Icon(Icons.info_outline),
                        onPressed: () => _showRoomDetails(room),
                        color: Colors.blue,
                        iconSize: 20,
                      ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  void _showRoomDetails(Room room) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(room.fullName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.people, size: 20),
                title: const Text('Capacité'),
                subtitle: Text(room.capacityText),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.build, size: 20),
                title: const Text('Équipements'),
                subtitle: Text(room.equipmentText),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on, size: 20),
                title: const Text('Localisation'),
                subtitle: Text(room.location),
              ),
              if (room.description != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.description, size: 20),
                  title: const Text('Description'),
                  subtitle: Text(room.description!),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _checkRoomAvailability(room);
            },
            child: const Text('Sélectionner'),
          ),
        ],
      ),
    );
  }

  Widget _buildImportantInfo() {
    return CustomCard(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informations importantes',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 12),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.info, color: Colors.blue, size: 20),
              title: Text('Les réservations sont soumises à validation'),
              dense: true,
            ),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.warning, color: Colors.orange, size: 20),
              title: Text('Annuler au moins 24h à l\'avance'),
              dense: true,
            ),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.check_circle, color: Colors.green, size: 20),
              title: Text('Confirmation par email envoyée'),
              dense: true,
            ),
            const SizedBox(height: 12),
            Text(
              '* Champs obligatoires',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _calculateDuration() {
    if (_startTime == null || _endTime == null) return '0h';
    
    final startMinutes = _startTime!.hour * 60 + _startTime!.minute;
    final endMinutes = _endTime!.hour * 60 + _endTime!.minute;
    final durationMinutes = endMinutes - startMinutes;
    
    if (durationMinutes <= 0) return '0h';
    
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    
    if (hours == 0) return '${minutes}min';
    if (minutes == 0) return '${hours}h';
    return '${hours}h ${minutes}min';
  }
}