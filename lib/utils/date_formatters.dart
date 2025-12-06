import 'package:intl/intl.dart';

class DateFormatters {
  // Formatters statiques
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
  static final DateFormat _timeFormat = DateFormat('HH:mm', 'fr_FR');
  static final DateFormat _dayMonthFormat = DateFormat('dd MMM', 'fr_FR');
  static final DateFormat _monthYearFormat = DateFormat('MMM yyyy', 'fr_FR');
  static final DateFormat _apiDateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _apiDateTimeFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
  static final DateFormat _fullDateWithDay = DateFormat('EEEE dd MMMM yyyy', 'fr_FR');
  static final DateFormat _shortDateWithDay = DateFormat('EEE dd/MM/yy', 'fr_FR');
  static final DateFormat _iso8601Format = DateFormat('yyyy-MM-ddTHH:mm:ssZ');

  // Méthodes de formatage principales
  static String formatDate(DateTime? date, {String? pattern}) {
    if (date == null) return 'Non spécifié';
    if (pattern != null) return DateFormat(pattern, 'fr_FR').format(date);
    return _dateFormat.format(date);
  }

  static String formatDateTime(DateTime? dateTime, {String? pattern}) {
    if (dateTime == null) return 'Non spécifié';
    if (pattern != null) return DateFormat(pattern, 'fr_FR').format(dateTime);
    return _dateTimeFormat.format(dateTime);
  }

  static String formatTime(DateTime? dateTime, {String? pattern}) {
    if (dateTime == null) return 'Non spécifié';
    if (pattern != null) return DateFormat(pattern, 'fr_FR').format(dateTime);
    return _timeFormat.format(dateTime);
  }

  static String formatDayMonth(DateTime? date) {
    if (date == null) return 'Non spécifié';
    return _dayMonthFormat.format(date);
  }

  static String formatMonthYear(DateTime? date) {
    if (date == null) return 'Non spécifié';
    return _monthYearFormat.format(date);
  }

  // Formatage pour API/REST
  static String formatApiDate(DateTime? date) {
    if (date == null) return '';
    return _apiDateFormat.format(date);
  }

  static String formatApiDateTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    return _apiDateTimeFormat.format(dateTime);
  }

  static String formatIso8601(DateTime? dateTime) {
    if (dateTime == null) return '';
    return _iso8601Format.format(dateTime);
  }

  // Formatage amélioré avec jours
  static String formatFullDateWithDay(DateTime? date) {
    if (date == null) return 'Non spécifié';
    return _fullDateWithDay.format(date);
  }

  static String formatShortDateWithDay(DateTime? date) {
    if (date == null) return 'Non spécifié';
    return _shortDateWithDay.format(date);
  }

  // Méthodes de parsing
  static DateTime? parseDate(String? dateString, {String? pattern}) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      if (pattern != null) return DateFormat(pattern, 'fr_FR').parse(dateString);
      return _dateFormat.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  static DateTime? parseDateTime(String? dateTimeString, {String? pattern}) {
    if (dateTimeString == null || dateTimeString.isEmpty) return null;
    try {
      if (pattern != null) return DateFormat(pattern, 'fr_FR').parse(dateTimeString);
      return _dateTimeFormat.parse(dateTimeString);
    } catch (e) {
      return null;
    }
  }

  static DateTime? parseApiDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      return _apiDateFormat.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  static DateTime? parseApiDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) return null;
    try {
      return _apiDateTimeFormat.parse(dateTimeString);
    } catch (e) {
      return null;
    }
  }

  static DateTime? parseIso8601(String? iso8601String) {
    if (iso8601String == null || iso8601String.isEmpty) return null;
    try {
      return DateTime.parse(iso8601String);
    } catch (e) {
      return null;
    }
  }

  // Temps relatif
  static String getRelativeTime(DateTime date, {bool short = false}) {
    final now = DateTime.now();
    final difference = date.difference(now);
    
    if (difference.inDays.abs() >= 365) {
      final years = (difference.inDays.abs() / 365).floor();
      if (difference.inDays > 0) {
        return short ? '+$y an${years > 1 ? 's' : ''}' : 'Dans $years an${years > 1 ? 's' : ''}';
      } else {
        return short ? '-$y an${years > 1 ? 's' : ''}' : 'Il y a $years an${years > 1 ? 's' : ''}';
      }
    } else if (difference.inDays.abs() >= 30) {
      final months = (difference.inDays.abs() / 30).floor();
      if (difference.inDays > 0) {
        return short ? '+$m mois' : 'Dans $months mois';
      } else {
        return short ? '-$m mois' : 'Il y a $months mois';
      }
    } else if (difference.inDays.abs() >= 7) {
      final weeks = (difference.inDays.abs() / 7).floor();
      if (difference.inDays > 0) {
        return short ? '+$w sem.' : 'Dans $weeks semaine${weeks > 1 ? 's' : ''}';
      } else {
        return short ? '-$w sem.' : 'Il y a $weeks semaine${weeks > 1 ? 's' : ''}';
      }
    } else if (difference.inDays > 0) {
      return short ? '+${difference.inDays}j' : 'Dans ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return short ? '+${difference.inHours}h' : 'Dans ${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return short ? '+${difference.inMinutes}min' : 'Dans ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    } else if (difference.inSeconds > 0) {
      return 'Dans quelques secondes';
    } else if (difference.inSeconds > -60) {
      return 'À l\'instant';
    } else if (difference.inMinutes > -60) {
      final minutes = -difference.inMinutes;
      return short ? '-${minutes}min' : 'Il y a $minutes minute${minutes > 1 ? 's' : ''}';
    } else if (difference.inHours > -24) {
      final hours = -difference.inHours;
      return short ? '-${hours}h' : 'Il y a $hours heure${hours > 1 ? 's' : ''}';
    } else {
      final days = -difference.inDays;
      return short ? '-${days}j' : 'Il y a $days jour${days > 1 ? 's' : ''}';
    }
  }

  // Utilitaires de date
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  static bool isSameWeek(DateTime date1, DateTime date2) {
    final startOfWeek1 = _getStartOfWeek(date1);
    final startOfWeek2 = _getStartOfWeek(date2);
    return isSameDay(startOfWeek1, startOfWeek2);
  }

  static bool isSameMonth(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month;
  }

  static DateTime getStartOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime getEndOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  static DateTime getStartOfWeek(DateTime date) {
    return _getStartOfWeek(date);
  }

  static DateTime getEndOfWeek(DateTime date) {
    final start = _getStartOfWeek(date);
    return start.add(const Duration(days: 6));
  }

  static DateTime getStartOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  static DateTime getEndOfMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0);
  }

  static DateTime _getStartOfWeek(DateTime date) {
    // Lundi comme premier jour de la semaine
    final day = date.weekday;
    final diff = date.weekday - DateTime.monday;
    return DateTime(date.year, date.month, date.day - (diff >= 0 ? diff : 6));
  }

  // Calcul d'âge
  static int calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    final month1 = now.month;
    final month2 = birthDate.month;
    if (month2 > month1) {
      age--;
    } else if (month1 == month2) {
      final day1 = now.day;
      final day2 = birthDate.day;
      if (day2 > day1) {
        age--;
      }
    }
    return age;
  }

  // Vérification de validité
  static bool isValidDate(String? dateString, {String? pattern}) {
    if (dateString == null || dateString.isEmpty) return false;
    try {
      final date = pattern != null 
          ? DateFormat(pattern, 'fr_FR').parse(dateString)
          : _dateFormat.parse(dateString);
      return date.year > 1900 && date.year < 2100;
    } catch (e) {
      return false;
    }
  }

  // Formatage de durée
  static String formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      final hours = duration.inHours;
      final minutes = duration.inMinutes.remainder(60);
      return '${hours}h${minutes > 0 ? ' ${minutes}min' : ''}';
    } else {
      return '${duration.inMinutes}min';
    }
  }
}