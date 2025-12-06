import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarWidget extends StatefulWidget {
  final DateTime? initialDay;
  final DateTime? selectedDay;
  final Function(DateTime) onDaySelected;
  final List<dynamic> Function(DateTime) eventLoader;
  final DateTime? firstDay;
  final DateTime? lastDay;
  final bool shouldCloseAfterSelection;
  final bool showTodayButton;
  final bool showHeader;
  final CalendarFormat initialFormat;
  final Color? selectedDayColor;
  final Color? todayColor;
  final Color? weekendTextColor;
  final Map<DateTime, List<dynamic>>? events;
  final Widget? headerBuilder;
  final String? locale;

  const CalendarWidget({
    super.key,
    this.initialDay,
    this.selectedDay,
    required this.onDaySelected,
    required this.eventLoader,
    this.firstDay,
    this.lastDay,
    this.shouldCloseAfterSelection = false,
    this.showTodayButton = true,
    this.showHeader = true,
    this.initialFormat = CalendarFormat.month,
    this.selectedDayColor,
    this.todayColor,
    this.weekendTextColor,
    this.events,
    this.headerBuilder,
    this.locale = 'fr_FR',
  });

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  late CalendarFormat _calendarFormat;
  late DateTime _focusedDay;
  late DateTime _firstDay;
  late DateTime _lastDay;

  @override
  void initState() {
    super.initState();
    _calendarFormat = widget.initialFormat;
    _focusedDay = widget.initialDay ?? DateTime.now();
    _firstDay = widget.firstDay ?? DateTime.utc(2023, 1, 1);
    _lastDay = widget.lastDay ?? DateTime.utc(2030, 12, 31);
  }

  void _goToToday() {
    setState(() {
      _focusedDay = DateTime.now();
    });
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _focusedDay = focusedDay;
    });
    widget.onDaySelected(selectedDay);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final selectedDayColor = widget.selectedDayColor ?? theme.primaryColor;
    final todayColor = widget.todayColor ?? theme.colorScheme.secondary;
    final weekendTextColor = widget.weekendTextColor ?? Colors.red;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // En-tête personnalisable
        if (widget.showHeader)
          widget.headerBuilder ??
              _buildDefaultHeader(theme, isDarkMode, todayColor),

        // Calendrier
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: isDarkMode ? theme.cardColor : Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TableCalendar(
              locale: widget.locale,
              firstDay: _firstDay,
              lastDay: _lastDay,
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) {
                return isSameDay(widget.selectedDay, day);
              },
              onDaySelected: _onDaySelected,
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
              eventLoader: widget.eventLoader,
              startingDayOfWeek: StartingDayOfWeek.monday,
              daysOfWeekVisible: true,
              sixWeekMonthsEnforced: true,
              shouldFillViewport: true,
              rowHeight: 48,
              availableGestures: AvailableGestures.all,
              calendarStyle: CalendarStyle(
                isTodayHighlighted: true,
                todayDecoration: BoxDecoration(
                  color: todayColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: todayColor,
                    width: 2,
                  ),
                ),
                selectedDecoration: BoxDecoration(
                  color: selectedDayColor,
                  shape: BoxShape.circle,
                ),
                todayTextStyle: TextStyle(
                  color: todayColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                selectedTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                defaultTextStyle: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                  fontSize: 16,
                ),
                weekendTextStyle: TextStyle(
                  color: weekendTextColor,
                  fontSize: 16,
                ),
                outsideTextStyle: TextStyle(
                  color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
                  fontSize: 16,
                ),
                disabledTextStyle: TextStyle(
                  color: isDarkMode ? Colors.grey[700] : Colors.grey[300],
                  fontSize: 16,
                ),
                markerDecoration: BoxDecoration(
                  color: theme.colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
                markerSize: 6,
                markerMargin: const EdgeInsets.symmetric(horizontal: 1),
                markersAlignment: Alignment.bottomCenter,
                markersMaxCount: 3,
                cellAlignment: Alignment.center,
                cellMargin: const EdgeInsets.all(2),
                canMarkersOverflow: false,
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
                formatButtonDecoration: BoxDecoration(
                  border: Border.all(color: selectedDayColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                formatButtonTextStyle: TextStyle(
                  color: selectedDayColor,
                  fontWeight: FontWeight.w600,
                ),
                formatButtonPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                titleTextStyle: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
                leftChevronIcon: Icon(
                  Icons.chevron_left,
                  color: selectedDayColor,
                  size: 24,
                ),
                rightChevronIcon: Icon(
                  Icons.chevron_right,
                  color: selectedDayColor,
                  size: 24,
                ),
                leftChevronMargin: const EdgeInsets.only(left: 8),
                rightChevronMargin: const EdgeInsets.only(right: 8),
                leftChevronPadding: EdgeInsets.zero,
                rightChevronPadding: EdgeInsets.zero,
                headerPadding: const EdgeInsets.only(bottom: 16),
                headerMargin: EdgeInsets.zero,
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                  fontSize: 14,
                ),
                weekendStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: weekendTextColor,
                  fontSize: 14,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isDarkMode
                          ? Colors.grey[700]!
                          : Colors.grey[300]!,
                      width: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultHeader(
    ThemeData theme,
    bool isDarkMode,
    Color todayColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Calendrier',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          if (widget.showTodayButton)
            ElevatedButton.icon(
              onPressed: _goToToday,
              icon: const Icon(Icons.today, size: 16),
              label: const Text('Aujourd\'hui'),
              style: ElevatedButton.styleFrom(
                backgroundColor: todayColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
        ],
      ),
    );
  }
}