import 'dart:convert';

enum DefenseStatus {
  scheduled,
  inProgress,
  completed,
  cancelled,
  delayed;

  String get displayName {
    switch (this) {
      case DefenseStatus.scheduled:
        return 'Programmé';
      case DefenseStatus.inProgress:
        return 'En cours';
      case DefenseStatus.completed:
        return 'Terminé';
      case DefenseStatus.cancelled:
        return 'Annulé';
      case DefenseStatus.delayed:
        return 'Reporté';
    }
  }

  Color get color {
    switch (this) {
      case DefenseStatus.scheduled:
        return Colors.blue;
      case DefenseStatus.inProgress:
        return Colors.orange;
      case DefenseStatus.completed:
        return Colors.green;
      case DefenseStatus.cancelled:
        return Colors.red;
      case DefenseStatus.delayed:
        return Colors.purple;
    }
  }
}

class Defense {
  final String id;
  final String thesisTitle;
  final DateTime scheduledDate;
  final String? studentId;
  final String? roomId;
  final List<String>? juryIds;
  final String? juryPresidentId;
  final int duration; // en minutes
  final String defenseType;
  final double? finalGrade;
  final String? remarks;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DefenseStatus status;

  const Defense({
    required this.id,
    required this.thesisTitle,
    required this.scheduledDate,
    this.studentId,
    this.roomId,
    this.juryIds,
    this.juryPresidentId,
    this.duration = 60,
    this.defenseType = 'Licence',
    this.finalGrade,
    this.remarks,
    this.createdAt,
    this.updatedAt,
    required this.status,
  });

  Defense copyWith({
    String? id,
    String? thesisTitle,
    DateTime? scheduledDate,
    String? studentId,
    String? roomId,
    List<String>? juryIds,
    String? juryPresidentId,
    int? duration,
    String? defenseType,
    double? finalGrade,
    String? remarks,
    DateTime? createdAt,
    DateTime? updatedAt,
    DefenseStatus? status,
  }) {
    return Defense(
      id: id ?? this.id,
      thesisTitle: thesisTitle ?? this.thesisTitle,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      studentId: studentId ?? this.studentId,
      roomId: roomId ?? this.roomId,
      juryIds: juryIds ?? this.juryIds,
      juryPresidentId: juryPresidentId ?? this.juryPresidentId,
      duration: duration ?? this.duration,
      defenseType: defenseType ?? this.defenseType,
      finalGrade: finalGrade ?? this.finalGrade,
      remarks: remarks ?? this.remarks,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
    );
  }

  factory Defense.fromJson(Map<String, dynamic> json) {
    try {
      return Defense(
        id: json['id']?.toString() ?? '',
        thesisTitle: json['thesisTitle'] ?? 
                    json['title'] ?? 
                    json['thesis_title'] ?? 
                    'Titre non spécifié',
        scheduledDate: DateTime.parse(
          json['scheduledDate'] ?? 
          json['scheduled_date'] ?? 
          DateTime.now().toIso8601String()
        ),
        studentId: json['studentId']?.toString() ?? json['student_id']?.toString(),
        roomId: json['roomId']?.toString() ?? json['room_id']?.toString(),
        juryIds: _parseJuryIds(json),
        juryPresidentId: json['juryPresidentId']?.toString() ?? 
                       json['jury_president_id']?.toString(),
        duration: (json['duration'] as int?) ?? 60,
        defenseType: json['defenseType'] ?? 
                    json['defense_type'] ?? 
                    json['type'] ?? 
                    'Licence',
        finalGrade: _parseDouble(json['finalGrade'] ?? json['final_grade']),
        remarks: json['remarks']?.toString() ?? json['comment']?.toString(),
        createdAt: json['createdAt'] != null 
            ? DateTime.parse(json['createdAt'])
            : json['created_at'] != null 
                ? DateTime.parse(json['created_at'])
                : null,
        updatedAt: json['updatedAt'] != null 
            ? DateTime.parse(json['updatedAt'])
            : json['updated_at'] != null 
                ? DateTime.parse(json['updated_at'])
                : null,
        status: _parseStatus(json['status']),
      );
    } catch (e) {
      throw FormatException('Erreur lors du parsing Defense: $e\nJSON: ${jsonEncode(json)}');
    }
  }

  static List<String>? _parseJuryIds(Map<String, dynamic> json) {
    final dynamic ids = json['juryIds'] ?? json['jury_ids'] ?? json['jury_members'];
    if (ids == null) return null;
    if (ids is List) {
      return ids.map((e) => e.toString()).toList();
    }
    if (ids is String) {
      return ids.split(',').map((e) => e.trim()).toList();
    }
    return null;
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static DefenseStatus _parseStatus(dynamic status) {
    if (status == null) return DefenseStatus.scheduled;
    
    final statusStr = status.toString().toLowerCase().trim();
    
    final Map<String, DefenseStatus> statusMap = {
      'scheduled': DefenseStatus.scheduled,
      'programmé': DefenseStatus.scheduled,
      'programmee': DefenseStatus.scheduled,
      'inprogress': DefenseStatus.inProgress,
      'in_progress': DefenseStatus.inProgress,
      'en cours': DefenseStatus.inProgress,
      'completed': DefenseStatus.completed,
      'terminé': DefenseStatus.completed,
      'termine': DefenseStatus.completed,
      'cancelled': DefenseStatus.cancelled,
      'annulé': DefenseStatus.cancelled,
      'annule': DefenseStatus.cancelled,
      'delayed': DefenseStatus.delayed,
      'reporté': DefenseStatus.delayed,
      'reporte': DefenseStatus.delayed,
    };
    
    return statusMap[statusStr] ?? DefenseStatus.scheduled;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'thesisTitle': thesisTitle,
      'scheduledDate': scheduledDate.toIso8601String(),
      'studentId': studentId,
      'roomId': roomId,
      'juryIds': juryIds,
      'juryPresidentId': juryPresidentId,
      'duration': duration,
      'defenseType': defenseType,
      'finalGrade': finalGrade,
      'remarks': remarks,
      'status': status.name,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  // Getters utiles
  String get formattedDate {
    final day = scheduledDate.day.toString().padLeft(2, '0');
    final month = scheduledDate.month.toString().padLeft(2, '0');
    final year = scheduledDate.year;
    return '$day/$month/$year';
  }

  String get formattedTime {
    final hour = scheduledDate.hour.toString().padLeft(2, '0');
    final minute = scheduledDate.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  DateTime get endTime => scheduledDate.add(Duration(minutes: duration));

  bool get isPast => scheduledDate.isBefore(DateTime.now());
  
  bool get isToday {
    final now = DateTime.now();
    return scheduledDate.day == now.day &&
           scheduledDate.month == now.month &&
           scheduledDate.year == now.year;
  }

  bool get isUpcoming => scheduledDate.isAfter(DateTime.now());
  
  bool get hasJury => juryIds != null && juryIds!.isNotEmpty;

  @override
  String toString() {
    return 'Defense(id: $id, title: "$thesisTitle", date: $formattedDate $formattedTime, status: ${status.displayName})';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Defense &&
            runtimeType == other.runtimeType &&
            id == other.id;
  }

  @override
  int get hashCode => id.hashCode;
}