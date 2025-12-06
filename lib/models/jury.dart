enum JuryRole {
  examiner,
  supervisor,
  president,
  reviewer;
  
  String get displayName {
    switch (this) {
      case JuryRole.examiner:
        return 'Examinateur';
      case JuryRole.supervisor:
        return 'Encadrant';
      case JuryRole.president:
        return 'Président';
      case JuryRole.reviewer:
        return 'Rapporteur';
    }
  }
  
  String get abbreviation {
    switch (this) {
      case JuryRole.examiner:
        return 'EX';
      case JuryRole.supervisor:
        return 'ENC';
      case JuryRole.president:
        return 'PR';
      case JuryRole.reviewer:
        return 'RAP';
    }
  }
}

class Jury {
  final String id;
  final String defenseId;
  final String professorId;
  final JuryRole role;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? orderIndex; // Pour l'ordre d'affichage
  
  // Related data (peuvent être chargées séparément)
  final String? professorName;
  final String? professorTitle;
  final String? professorEmail;
  final String? professorDepartment;
  
  const Jury({
    required this.id,
    required this.defenseId,
    required this.professorId,
    this.role = JuryRole.examiner,
    this.createdAt,
    this.updatedAt,
    this.orderIndex,
    this.professorName,
    this.professorTitle,
    this.professorEmail,
    this.professorDepartment,
  });
  
  factory Jury.fromJson(Map<String, dynamic> json) {
    try {
      return Jury(
        id: json['id']?.toString() ?? '',
        defenseId: json['defenseId']?.toString() ?? 
                   json['defense_id']?.toString() ?? '',
        professorId: json['professorId']?.toString() ?? 
                     json['professor_id']?.toString() ?? '',
        role: _parseRole(json['role']),
        createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
        updatedAt: _parseDateTime(json['updatedAt'] ?? json['updated_at']),
        orderIndex: json['orderIndex'] ?? json['order_index'],
        professorName: json['professorName']?.toString() ?? 
                       json['professor_name']?.toString(),
        professorTitle: json['professorTitle']?.toString() ?? 
                        json['professor_title']?.toString(),
        professorEmail: json['professorEmail']?.toString() ?? 
                        json['professor_email']?.toString(),
        professorDepartment: json['professorDepartment']?.toString() ?? 
                             json['professor_department']?.toString(),
      );
    } catch (e) {
      throw FormatException('Erreur lors du parsing Jury: $e\nJSON: ${jsonEncode(json)}');
    }
  }
  
  static JuryRole _parseRole(dynamic role) {
    if (role == null) return JuryRole.examiner;
    
    final roleStr = role.toString().toLowerCase().trim();
    
    final Map<String, JuryRole> roleMap = {
      'examiner': JuryRole.examiner,
      'examinateur': JuryRole.examiner,
      'supervisor': JuryRole.supervisor,
      'encadrant': JuryRole.supervisor,
      'president': JuryRole.president,
      'président': JuryRole.president,
      'reviewer': JuryRole.reviewer,
      'rapporteur': JuryRole.reviewer,
      'membre': JuryRole.examiner,
      'member': JuryRole.examiner,
    };
    
    return roleMap[roleStr] ?? JuryRole.examiner;
  }
  
  static DateTime? _parseDateTime(dynamic date) {
    if (date == null) return null;
    if (date is DateTime) return date;
    if (date is String) {
      try {
        return DateTime.parse(date);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'defenseId': defenseId,
      'professorId': professorId,
      'role': role.name,
      if (orderIndex != null) 'orderIndex': orderIndex,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }
  
  // Getters pratiques
  bool get isSupervisor => role == JuryRole.supervisor;
  bool get isPresident => role == JuryRole.president;
  bool get isReviewer => role == JuryRole.reviewer;
  bool get isExaminer => role == JuryRole.examiner;
  
  String get displayRole => role.displayName;
  String get roleAbbreviation => role.abbreviation;
  
  // Pour l'affichage dans les listes
  String get displayName {
    final name = professorName ?? 'Professeur';
    final title = professorTitle != null ? ' ($professorTitle)' : '';
    return '$name$title';
  }
  
  // Pour l'affichage compact
  String get shortDisplay {
    return '${roleAbbreviation}: ${professorName?.split(' ').last ?? 'N/A'}';
  }
  
  Jury copyWith({
    String? id,
    String? defenseId,
    String? professorId,
    JuryRole? role,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? orderIndex,
    String? professorName,
    String? professorTitle,
    String? professorEmail,
    String? professorDepartment,
  }) {
    return Jury(
      id: id ?? this.id,
      defenseId: defenseId ?? this.defenseId,
      professorId: professorId ?? this.professorId,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      orderIndex: orderIndex ?? this.orderIndex,
      professorName: professorName ?? this.professorName,
      professorTitle: professorTitle ?? this.professorTitle,
      professorEmail: professorEmail ?? this.professorEmail,
      professorDepartment: professorDepartment ?? this.professorDepartment,
    );
  }
  
  // Pour trier les jurys par rôle
  static int compareByRole(Jury a, Jury b) {
    const roleOrder = {
      JuryRole.president: 0,
      JuryRole.reviewer: 1,
      JuryRole.supervisor: 2,
      JuryRole.examiner: 3,
    };
    
    final orderA = roleOrder[a.role] ?? 4;
    final orderB = roleOrder[b.role] ?? 4;
    
    if (orderA != orderB) return orderA.compareTo(orderB);
    
    // Si même rôle, tri par ordre index
    final indexA = a.orderIndex ?? 999;
    final indexB = b.orderIndex ?? 999;
    return indexA.compareTo(indexB);
  }
  
  @override
  String toString() {
    return 'Jury(id: $id, defense: $defenseId, professor: $professorId, role: ${role.displayName})';
  }
  
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Jury &&
            runtimeType == other.runtimeType &&
            id == other.id;
  }
  
  @override
  int get hashCode => id.hashCode;
}