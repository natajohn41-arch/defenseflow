import 'dart:async';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../models/room.dart';
import '../../widgets/room/room_card.dart';

class RoomCalendarScreen extends StatefulWidget {
  const RoomCalendarScreen({super.key});

  @override
  State<RoomCalendarScreen> createState() => _RoomCalendarScreenState();
}

class _RoomCalendarScreenState extends State<RoomCalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Room? _selectedRoom;
  
  // Données de test - normalement viendraient d'un provider
  final List<Room> _rooms = [
    Room(
      id: '1',
      name: 'A101',
      building: 'Bâtiment A',
      type: RoomType.classroom,
      capacity: 30,
      equipment: ['Projecteur', 'Tableau blanc', 'WiFi'],
      status: RoomStatus.available,
      floor: '1er étage',
      area: 50.0,
      features: ['Climatisation', 'Accès PMR'],
    ),
    Room(
      id: '2',
      name: 'B201',
      building: 'Bâtiment B',
      type: RoomType.amphitheater,
      capacity: 120,
      equipment: ['Projecteur HD', 'Sonorisation', 'Micros'],
      status: RoomStatus.available,
      floor: '2ème étage',
      area: 200.0,
      features: ['Écran géant', 'Sièges confort'],
    ),
    Room(
      id: '3',
      name: 'C301',
      building: 'Bâtiment C',
      type: RoomType.computerLab,
      capacity: 25,
      equipment: ['Ordinateurs', 'Serveur local', 'Switch réseau'],
      status: RoomStatus.maintenance,
      floor: '3ème étage',
      area: 80.0,
      features: ['Connexion fibre', 'Clé USB fournie'],
    ),
  ];
  
  // Événements avec référence aux salles réelles
  final Map<DateTime, List<CalendarEvent>> _events = {};
  
  @override
  void initState() {
    super.initState();
    _initializeEvents();
  }
  
  void _initializeEvents() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    _events[today] = [
      CalendarEvent(
        title: 'Soutenance Master Informatique',
        room: _rooms[0],
        time: '14:00 - 15:30',
        type: EventType.defense,
        organizer: 'Prof. Martin',
      ),
      CalendarEvent(
        title: 'Réunion département Mathématiques',
        room: _rooms[1],
        time: '10:00 - 12:00',
        type: EventType.meeting,
        organizer: 'Dr. Lefevre',
      ),
    ];
    
    _events[today.add(const Duration(days: 1))] = [
      CalendarEvent(
        title: 'Cours Algorithmique Avancée',
        room: _rooms[0],
        time: '08:30 - 10:00',
        type: EventType.course,
        organizer: 'Prof. Dubois',
      ),
    ];
    
    _events[today.add(const Duration(days: 2))] = [
      CalendarEvent(
        title: 'Soutenance Thèse Doctorat',
        room: _rooms[1],
        time: '09:00 - 12:00',
        type: EventType.defense,
        organizer: 'Prof. Leroy',
      ),
      CalendarEvent(
        title: 'Séminaire Recherche IA',
        room: _rooms[0],
        time: '14:00 - 17:00',
        type: EventType.seminar,
        organizer: 'Dr. Moreau',
      ),
    ];
  }
  
  List<CalendarEvent> _getEventsForDay(DateTime day) {
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _events[normalizedDay] ?? [];
  }
  
  List<CalendarEvent> _getFilteredEvents(DateTime day) {
    final events = _getEventsForDay(day);
    
    if (_selectedRoom == null) {
      return events;
    }
    
    return events.where((event) => event.room.id == _selectedRoom!.id).toList();
  }
  
  Future<void> _showRoomFilterDialog() async {
    final result = await showDialog<Room?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtrer par salle'),
        content: SizedBox(
          width: double.minPositive,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Option "Toutes les salles"
              ListTile(
                leading: const Icon(Icons.all_inclusive, color: Colors.blue),
                title: const Text('Toutes les salles'),
                onTap: () => Navigator.pop(context, null),
                tileColor: _selectedRoom == null 
                    ? Colors.blue[50] 
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              
              const Divider(height: 1),
              
              // Liste des salles
              ..._rooms.map((room) {
                return ListTile(
                  leading: Icon(room.type.icon, color: room.status.color),
                  title: Text(room.fullName),
                  subtitle: Text('${room.capacity} places • ${room.floor ?? "N/C"}'),
                  trailing: room.status == RoomStatus.available
                      ? const Icon(Icons.check_circle, color: Colors.green, size: 16)
                      : null,
                  onTap: () => Navigator.pop(context, room),
                  tileColor: _selectedRoom?.id == room.id 
                      ? Colors.blue[50] 
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
    
    if (result != null || (_selectedRoom != null && result == null)) {
      setState(() {
        _selectedRoom = result;
      });
    }
  }
  
  void _navigateToEventDetails(CalendarEvent event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(event.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Informations de base
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(event.type.icon, color: event.type.color),
                title: const Text('Type d\'événement'),
                subtitle: Text(event.type.displayName),
              ),
              
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule, color: Colors.grey),
                title: const Text('Horaire'),
                subtitle: Text(event.time),
              ),
              
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person, color: Colors.grey),
                title: const Text('Organisateur'),
                subtitle: Text(event.organizer),
              ),
              
              const Divider(),
              
              // Informations sur la salle
              const Text(
                'Salle attribuée',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              RoomCard(
                room: event.room,
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Naviguer vers détails de la salle
                },
                compact: true,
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
              // TODO: Actions supplémentaires
              Navigator.pop(context);
            },
            child: const Text('Voir la salle'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredEvents = _getFilteredEvents(_selectedDay ?? DateTime.now());
    
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Calendrier des salles',
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            tooltip: 'Filtrer par salle',
            onPressed: _showRoomFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.calendar_view_day),
            tooltip: 'Vue par jour',
            onPressed: () {
              setState(() {
                _calendarFormat = _calendarFormat == CalendarFormat.month
                    ? CalendarFormat.week
                    : CalendarFormat.month;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Indicateur de salle sélectionnée
          _buildRoomIndicator(),
          
          // Calendrier
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: TableCalendar(
              firstDay: DateTime.utc(DateTime.now().year - 1, 1, 1),
              lastDay: DateTime.utc(DateTime.now().year + 1, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onPageChanged: (focusedDay) {
                setState(() {
                  _focusedDay = focusedDay;
                });
              },
              calendarFormat: _calendarFormat,
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              eventLoader: _getEventsForDay,
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                todayTextStyle: const TextStyle(color: Colors.white),
                selectedTextStyle: const TextStyle(color: Colors.white),
                markersAutoAligned: true,
                markerDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
                markerSize: 6,
                markerMargin: const EdgeInsets.symmetric(horizontal: 0.5),
                outsideDaysVisible: false,
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
                formatButtonDecoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                formatButtonTextStyle: TextStyle(
                  color: Theme.of(context).primaryColor,
                ),
                titleTextStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                leftChevronIcon: const Icon(Icons.chevron_left),
                rightChevronIcon: const Icon(Icons.chevron_right),
              ),
              daysOfWeekStyle: const DaysOfWeekStyle(
                weekdayStyle: TextStyle(fontWeight: FontWeight.w600),
                weekendStyle: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Titre des événements
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.event_note, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      'Événements ${_formatDate(_selectedDay ?? DateTime.now())}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                if (filteredEvents.isNotEmpty)
                  Chip(
                    label: Text('${filteredEvents.length} événement(s)'),
                    backgroundColor: Colors.blue[100],
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Liste des événements
          Expanded(
            child: _buildEventsList(filteredEvents),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Naviguer vers la création d'événement
        },
        tooltip: 'Ajouter un événement',
        child: const Icon(Icons.add),
      ),
    );
  }
  
  Widget _buildRoomIndicator() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: _showRoomFilterDialog,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _selectedRoom == null ? Colors.blue[50] : _selectedRoom!.status.color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _selectedRoom == null 
                  ? Colors.blue[100]! 
                  : _selectedRoom!.status.color.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                _selectedRoom?.type.icon ?? Icons.all_inclusive,
                color: _selectedRoom == null ? Colors.blue : _selectedRoom!.status.color,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedRoom?.fullName ?? 'Toutes les salles',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: _selectedRoom == null ? Colors.blue : Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (_selectedRoom != null)
                      Text(
                        '${_selectedRoom!.capacity} places • ${_selectedRoom!.floor ?? "N/C"}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (_selectedRoom != null) _selectedRoom!.statusChip,
              const Icon(Icons.arrow_drop_down, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildEventsList(List<CalendarEvent> events) {
    if (events.isEmpty) {
      return _buildEmptyState();
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return _buildEventCard(event);
      },
    );
  }
  
  Widget _buildEventCard(CalendarEvent event) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: event.type.color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: event.type.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            event.type.icon,
            color: event.type.color,
            size: 28,
          ),
        ),
        title: Text(
          event.title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.schedule, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  event.time,
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.person, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  event.organizer,
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: event.room.status.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: event.room.status.color.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(event.room.type.icon, size: 12, color: event.room.status.color),
                      const SizedBox(width: 4),
                      Text(
                        event.room.name,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: event.room.status.color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${event.room.capacity} places',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () => _navigateToEventDetails(event),
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_busy,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 24),
            Text(
              _selectedRoom == null
                  ? 'Aucun événement programmé'
                  : 'Aucun événement pour ${_selectedRoom!.name}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              _selectedRoom == null
                  ? 'Ajoutez des événements ou changez de date'
                  : 'La salle n\'a pas d\'événement programmé pour cette date',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (_selectedRoom != null)
              ElevatedButton.icon(
                onPressed: _showRoomFilterDialog,
                icon: const Icon(Icons.all_inclusive, size: 18),
                label: const Text('Voir toutes les salles'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[50],
                  foregroundColor: Colors.blue,
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));
    
    final targetDate = DateTime(date.year, date.month, date.day);
    
    if (targetDate == today) return 'd\'aujourd\'hui';
    if (targetDate == tomorrow) return 'de demain';
    if (targetDate == yesterday) return 'd\'hier';
    
    return 'du ${date.day}/${date.month}/${date.year}';
  }
}

// Classes pour les événements
enum EventType {
  defense,
  course,
  meeting,
  seminar,
  exam,
  other;

  String get displayName {
    switch (this) {
      case EventType.defense:
        return 'Soutenance';
      case EventType.course:
        return 'Cours';
      case EventType.meeting:
        return 'Réunion';
      case EventType.seminar:
        return 'Séminaire';
      case EventType.exam:
        return 'Examen';
      case EventType.other:
        return 'Autre';
    }
  }

  IconData get icon {
    switch (this) {
      case EventType.defense:
        return Icons.gavel;
      case EventType.course:
        return Icons.school;
      case EventType.meeting:
        return Icons.people;
      case EventType.seminar:
        return Icons.record_voice_over;
      case EventType.exam:
        return Icons.assignment;
      case EventType.other:
        return Icons.event;
    }
  }

  Color get color {
    switch (this) {
      case EventType.defense:
        return Colors.purple;
      case EventType.course:
        return Colors.blue;
      case EventType.meeting:
        return Colors.green;
      case EventType.seminar:
        return Colors.orange;
      case EventType.exam:
        return Colors.red;
      case EventType.other:
        return Colors.grey;
    }
  }
}

class CalendarEvent {
  final String title;
  final Room room;
  final String time;
  final EventType type;
  final String organizer;
  final String? description;
  final List<String>? participants;

  CalendarEvent({
    required this.title,
    required this.room,
    required this.time,
    this.type = EventType.other,
    required this.organizer,
    this.description,
    this.participants,
  });
}