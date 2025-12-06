import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../providers/defense_provider.dart';
import '../../providers/calendar_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/custom_card.dart';
import '../../widgets/defense/defense_card.dart';
import '../../constants/route_names.dart';

class DefenseCalendarScreen extends StatefulWidget {
  const DefenseCalendarScreen({Key? key}) : super(key: key);

  @override
  State<DefenseCalendarScreen> createState() => _DefenseCalendarScreenState();
}

class _DefenseCalendarScreenState extends State<DefenseCalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  
  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }
  
  Future<void> _loadInitialData() async {
    final defenseProvider = context.read<DefenseProvider>();
    final calendarProvider = context.read<CalendarProvider>();
    
    try {
      await Future.wait([
        defenseProvider.loadDefenses(refresh: true),
        defenseProvider.loadTodayDefenses(),
      ]);
      
      // Mettre à jour le provider de calendrier
      calendarProvider.goToDate(_focusedDay);
    } catch (e) {
      if (kDebugMode) {
        print('DefenseCalendarScreen loadInitialData error: $e');
      }
    }
  }
  
  Future<void> _refreshData() async {
    final defenseProvider = context.read<DefenseProvider>();
    await defenseProvider.loadDefenses(refresh: true);
  }
  
  void _navigateToAddDefense() {
    Navigator.pushNamed(context, RouteNames.addDefense);
  }
  
  void _showFilters() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return _buildFiltersBottomSheet();
      },
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defenseProvider = context.watch<DefenseProvider>();
    final calendarProvider = context.watch<CalendarProvider>();
    
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Calendrier des soutenances',
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilters,
            tooltip: 'Filtres',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToAddDefense,
            tooltip: 'Ajouter une soutenance',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: defenseProvider.isLoading ? null : _refreshData,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: Column(
        children: [
          // Calendrier
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: TableCalendar(
              firstDay: DateTime.now().subtract(const Duration(days: 365)),
              lastDay: DateTime.now().add(const Duration(days: 365)),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                calendarProvider.goToDate(selectedDay);
              },
              onPageChanged: (focusedDay) {
                setState(() => _focusedDay = focusedDay);
              },
              calendarFormat: _calendarFormat,
              onFormatChanged: (format) {
                setState(() => _calendarFormat = format);
              },
              eventLoader: (day) {
                return defenseProvider.getDefensesByDate(day);
              },
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: theme.primaryColor,
                  shape: BoxShape.circle,
                ),
                todayTextStyle: TextStyle(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
                selectedTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                markersAutoAligned: true,
                markerDecoration: BoxDecoration(
                  color: Colors.red.shade400,
                  shape: BoxShape.circle,
                ),
                markerSize: 6,
                markerMargin: const EdgeInsets.symmetric(horizontal: 1),
                outsideDaysVisible: false,
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: true,
                formatButtonShowsNext: false,
                formatButtonDecoration: BoxDecoration(
                  border: Border.all(color: theme.primaryColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                formatButtonTextStyle: TextStyle(color: theme.primaryColor),
                titleCentered: true,
                titleTextStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                leftChevronIcon: Icon(
                  Icons.chevron_left,
                  color: theme.primaryColor,
                ),
                rightChevronIcon: Icon(
                  Icons.chevron_right,
                  color: theme.primaryColor,
                ),
              ),
              daysOfWeekStyle: const DaysOfWeekStyle(
                weekdayStyle: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                weekendStyle: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
            ),
          ),
          
          // En-tête de la liste
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  _selectedDay != null
                      ? _formatDate(_selectedDay!)
                      : 'Soutenances',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Chip(
                  label: Text(
                    '${defenseProvider.getDefensesByDate(_selectedDay ?? DateTime.now()).length}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: theme.primaryColor,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Liste des soutenances
          Expanded(
            child: _buildDefensesList(defenseProvider),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDefensesList(DefenseProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    
    final defenses = provider.getDefensesByDate(_selectedDay ?? DateTime.now());
    
    if (defenses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 80,
              color: Theme.of(context).disabledColor,
            ),
            const SizedBox(height: 16),
            Text(
              _selectedDay != null
                  ? 'Aucune soutenance le ${_formatDate(_selectedDay!)}'
                  : 'Aucune soutenance',
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).disabledColor,
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _navigateToAddDefense,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter une soutenance'),
            ),
          ],
        ),
      );
    }
    
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: defenses.length,
        itemBuilder: (context, index) {
          final defense = defenses[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: DefenseCard(
              defense: defense,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  RouteNames.defenseDetail,
                  arguments: defense.id,
                );
              },
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildFiltersBottomSheet() {
    final defenseProvider = context.read<DefenseProvider>();
    
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filtres',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // Filtre par statut
          const Text(
            'Statut',
            style: TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: DefenseStatus.values.map((status) {
              return FilterChip(
                label: Text(status.displayName),
                selected: defenseProvider.filterStatus == status,
                onSelected: (selected) {
                  defenseProvider.setFilterStatus(
                    selected ? status : null,
                  );
                  Navigator.pop(context);
                },
                backgroundColor: status.color.withOpacity(0.1),
                selectedColor: status.color,
                labelStyle: TextStyle(
                  color: defenseProvider.filterStatus == status
                      ? Colors.white
                      : Colors.black87,
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 20),
          
          // Boutons d'action
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    defenseProvider.clearFilters();
                    Navigator.pop(context);
                  },
                  child: const Text('Effacer les filtres'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Appliquer'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(date.year, date.month, date.day);
    
    if (selected == today) {
      return 'Soutenances d\'aujourd\'hui';
    }
    
    final yesterday = today.subtract(const Duration(days: 1));
    if (selected == yesterday) {
      return 'Soutenances d\'hier';
    }
    
    final tomorrow = today.add(const Duration(days: 1));
    if (selected == tomorrow) {
      return 'Soutenances de demain';
    }
    
    return 'Soutenances du ${_formatDateOnly(date)}';
  }
  
  String _formatDateOnly(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    return '$day/$month/$year';
  }
}