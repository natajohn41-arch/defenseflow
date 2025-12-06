import 'package:flutter/foundation.dart';

enum CalendarViewType {
  month,
  week,
  day,
  agenda;

  String get displayName {
    switch (this) {
      case CalendarViewType.month:
        return 'Mois';
      case CalendarViewType.week:
        return 'Semaine';
      case CalendarViewType.day:
        return 'Jour';
      case CalendarViewType.agenda:
        return 'Agenda';
    }
  }

  bool get showMonthView => this == CalendarViewType.month;
  bool get showWeekView => this == CalendarViewType.week;
  bool get showDayView => this == CalendarViewType.day;
  bool get showAgendaView => this == CalendarViewType.agenda;
}

class CalendarProvider with ChangeNotifier, DiagnosticableTreeMixin {
  DateTime _selectedDate = DateTime.now();
  CalendarViewType _viewType = CalendarViewType.month;
  bool _showWeekends = true;
  bool _showCompleted = true;
  bool _showCancelled = false;
  bool _showPastEvents = true;
  bool _showRoomDetails = true;
  DateTime? _focusedDay;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;

  DateTime get selectedDate => _selectedDate;
  CalendarViewType get viewType => _viewType;
  bool get showWeekends => _showWeekends;
  bool get showCompleted => _showCompleted;
  bool get showCancelled => _showCancelled;
  bool get showPastEvents => _showPastEvents;
  bool get showRoomDetails => _showRoomDetails;
  DateTime? get focusedDay => _focusedDay;
  DateTime? get rangeStart => _rangeStart;
  DateTime? get rangeEnd => _rangeEnd;

  void selectDate(DateTime date) {
    _selectedDate = date;
    _focusedDay = date;
    notifyListeners();
  }

  void setFocusedDay(DateTime? day) {
    _focusedDay = day;
    notifyListeners();
  }

  void setViewType(CalendarViewType type) {
    _viewType = type;
    notifyListeners();
  }

  void setRange(DateTime? start, DateTime? end) {
    _rangeStart = start;
    _rangeEnd = end;
    notifyListeners();
  }

  void toggleWeekends() {
    _showWeekends = !_showWeekends;
    notifyListeners();
  }

  void toggleCompleted() {
    _showCompleted = !_showCompleted;
    notifyListeners();
  }

  void toggleCancelled() {
    _showCancelled = !_showCancelled;
    notifyListeners();
  }

  void togglePastEvents() {
    _showPastEvents = !_showPastEvents;
    notifyListeners();
  }

  void toggleRoomDetails() {
    _showRoomDetails = !_showRoomDetails;
    notifyListeners();
  }

  void goToToday() {
    final now = DateTime.now();
    _selectedDate = now;
    _focusedDay = now;
    notifyListeners();
  }

  void goToPrevious() {
    switch (_viewType) {
      case CalendarViewType.month:
        _selectedDate = DateTime(
          _selectedDate.year,
          _selectedDate.month - 1,
          _selectedDate.day,
        );
        break;
      case CalendarViewType.week:
        _selectedDate = _selectedDate.subtract(const Duration(days: 7));
        break;
      case CalendarViewType.day:
        _selectedDate = _selectedDate.subtract(const Duration(days: 1));
        break;
      case CalendarViewType.agenda:
        _selectedDate = _selectedDate.subtract(const Duration(days: 1));
        break;
    }
    _focusedDay = _selectedDate;
    notifyListeners();
  }

  void goToNext() {
    switch (_viewType) {
      case CalendarViewType.month:
        _selectedDate = DateTime(
          _selectedDate.year,
          _selectedDate.month + 1,
          _selectedDate.day,
        );
        break;
      case CalendarViewType.week:
        _selectedDate = _selectedDate.add(const Duration(days: 7));
        break;
      case CalendarViewType.day:
        _selectedDate = _selectedDate.add(const Duration(days: 1));
        break;
      case CalendarViewType.agenda:
        _selectedDate = _selectedDate.add(const Duration(days: 1));
        break;
    }
    _focusedDay = _selectedDate;
    notifyListeners();
  }

  void goToDate(DateTime date) {
    _selectedDate = date;
    _focusedDay = date;
    notifyListeners();
  }

  void resetToDefaults() {
    _selectedDate = DateTime.now();
    _viewType = CalendarViewType.month;
    _showWeekends = true;
    _showCompleted = true;
    _showCancelled = false;
    _showPastEvents = true;
    _showRoomDetails = true;
    _focusedDay = null;
    _rangeStart = null;
    _rangeEnd = null;
    notifyListeners();
  }

  // Méthodes utilitaires
  DateTime get startOfMonth {
    return DateTime(_selectedDate.year, _selectedDate.month, 1);
  }

  DateTime get endOfMonth {
    return DateTime(
      _selectedDate.year,
      _selectedDate.month + 1,
      0,
      23,
      59,
      59,
    );
  }

  DateTime get startOfWeek {
    final weekDay = _selectedDate.weekday;
    return _selectedDate.subtract(Duration(days: weekDay - 1));
  }

  DateTime get endOfWeek {
    final weekDay = _selectedDate.weekday;
    return _selectedDate.add(Duration(days: 7 - weekDay));
  }

  List<DateTime> get visibleDays {
    switch (_viewType) {
      case CalendarViewType.month:
        return _getDaysInMonth(_selectedDate);
      case CalendarViewType.week:
        return _getDaysInWeek(_selectedDate);
      case CalendarViewType.day:
        return [_selectedDate];
      case CalendarViewType.agenda:
        final start = _selectedDate.subtract(const Duration(days: 7));
        final end = _selectedDate.add(const Duration(days: 14));
        return _getDaysInRange(start, end);
    }
  }

  List<DateTime> _getDaysInMonth(DateTime date) {
    final firstDay = DateTime(date.year, date.month, 1);
    final lastDay = DateTime(date.year, date.month + 1, 0);
    
    // Ajuster pour commencer par lundi
    final firstWeekday = firstDay.weekday;
    final startDate = firstDay.subtract(Duration(days: firstWeekday - 1));
    
    final days = <DateTime>[];
    for (var i = 0; i < 42; i++) { // 6 semaines maximum
      days.add(startDate.add(Duration(days: i)));
    }
    return days;
  }

  List<DateTime> _getDaysInWeek(DateTime date) {
    final firstDay = date.subtract(Duration(days: date.weekday - 1));
    final days = <DateTime>[];
    for (var i = 0; i < 7; i++) {
      days.add(firstDay.add(Duration(days: i)));
    }
    return days;
  }

  List<DateTime> _getDaysInRange(DateTime start, DateTime end) {
    final days = <DateTime>[];
    var current = start;
    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      days.add(current);
      current = current.add(const Duration(days: 1));
    }
    return days;
  }

  bool isSelectedDay(DateTime date) {
    return _selectedDate.year == date.year &&
           _selectedDate.month == date.month &&
           _selectedDate.day == date.day;
  }

  bool isToday(DateTime date) {
    final now = DateTime.now();
    return now.year == date.year &&
           now.month == date.month &&
           now.day == date.day;
  }

  bool isWeekend(DateTime date) {
    return date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('selectedDate', _selectedDate.toString()));
    properties.add(EnumProperty('viewType', _viewType));
    properties.add(DiagnosticsProperty<bool>('showWeekends', _showWeekends));
    properties.add(DiagnosticsProperty<bool>('showCompleted', _showCompleted));
    properties.add(DiagnosticsProperty<bool>('showCancelled', _showCancelled));
    properties.add(DiagnosticsProperty<bool>('showPastEvents', _showPastEvents));
    properties.add(StringProperty('focusedDay', _focusedDay?.toString()));
  }
}