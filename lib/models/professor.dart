import 'dart:convert';

enum ProfessorTitle {
  professor,
  associateProfessor,
  assistantProfessor,
  lecturer,
  researcher,
  other;

  String get displayName {
    switch (this) {
      case ProfessorTitle.professor:
        return 'Professeur';
      case ProfessorTitle.associateProfessor:
        return 'Professeur associé';
      case ProfessorTitle.assistantProfessor:
        return 'Professeur assistant';
      case ProfessorTitle.lecturer:
        return 'Chargé de cours';
      case ProfessorTitle.researcher:
        return 'Chercheur';
      case ProfessorTitle.other:
        return 'Autre';
    }
  }

  String get abbreviation {
    switch (this) {
      case ProfessorTitle.professor:
        return 'Pr.';
      case ProfessorTitle.associateProfessor:
        return 'Pr. assoc.';
      case ProfessorTitle.assistantProfessor:
        return 'Pr. assis.';
      case ProfessorTitle.lecturer:
        return 'Ch. cours';
      case ProfessorTitle.researcher:
        return 'Cher.';
      case ProfessorTitle.other:
        return '';
    }
  }
}

class Professor {
  final String id;
  final String userId;
  final String department;
  final ProfessorTitle? title;
  final String? officeNumber;
  final String? phone;
  final String? email;
  final String firstName;
  final String lastName;
  final String? photoUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<String>? expertise;
  final int? maxDefensesPerMonth;
  final bool isActive;

  const Professor({
    required this.id,
    required this.userId,
    required this.department,
    this.title,
    this.officeNumber,
    this.phone,
    this.email,
    required this.firstName,
    required this.lastName,
    this.photoUrl,
    this.createdAt,
    this.updatedAt,
    this.expertise,
    this.maxDefensesPerMonth,
    this.isActive = true,
  });

  factory Professor.fromJson(Map<String, dynamic> json) {
    try {
      return Professor(
        id: json['id']?.toString() ?? '',
        userId: json['userId']?.toString() ?? 
                json['user_id']?.toString() ?? '',
        department: json['department']?.toString() ?? 'Non spécifié',
        title: _parseTitle(json['title']),
        officeNumber: json['officeNumber']?.toString() ?? 
                      json['office_number']?.toString(),
        phone: json['phone']?.toString() ?? 
               json['phoneNumber']?.toString() ?? 
               json['phone_number']?.toString(),
        email: json['email']?.toString() ?? 
               json['emailAddress']?.toString() ?? 
               json['email_address']?.toString(),
        firstName: json['firstName']?.toString() ?? 
                   json['first_name']?.toString() ?? 
                   'Prénom',
        lastName: json['lastName']?.toString() ?? 
                  json['last_name']?.toString() ?? 
                  'Nom',
        photoUrl: json['photoUrl']?.toString() ?? 
                  json['photo_url']?.toString() ?? 
                  json['avatar']?.toString(),
        createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
        updatedAt: _parseDateTime(json['updatedAt'] ?? json['updated_at']),
        expertise: _parseExpertise(json['expertise']),
        maxDefensesPerMonth: json['maxDefensesPerMonth'] ?? 
                             json['max_defenses_per_month'] ?? 
                             json['max_defenses'],
        isActive: json['isActive'] as bool? ?? 
                  json['is_active'] as bool? ?? 
                  true,
      );
    } catch (e) {
      throw FormatException('Erreur lors du parsing Professor: $e\nJSON: ${jsonEncode(json)}');
    }
  }

  static ProfessorTitle? _parseTitle(dynamic title) {
    if (title == null) return null;
    
    final titleStr = title.toString().toLowerCase().trim();
    
    final Map<String, ProfessorTitle> titleMap = {
      'professor': ProfessorTitle.professor,
      'professeur': ProfessorTitle.professor,
      'pr': ProfessorTitle.professor,
      'associate professor': ProfessorTitle.associateProfessor,
      'professeur associé': ProfessorTitle.associateProfessor,
      'professeur associe': ProfessorTitle.associateProfessor,
      'assistant professor': ProfessorTitle.assistantProfessor,
      'professeur assistant': ProfessorTitle.assistantProfessor,
      'lecturer': ProfessorTitle.lecturer,
      'chargé de cours': ProfessorTitle.lecturer,
      'charge de cours': ProfessorTitle.lecturer,
      'researcher': ProfessorTitle.researcher,
      'chercheur': ProfessorTitle.researcher,
      'other': ProfessorTitle.other,
      'autre': ProfessorTitle.other,
    };
    
    return titleMap[titleStr];
  }

  static List<String>? _parseExpertise(dynamic expertise) {
    if (expertise == null) return null;
    if (expertise is List) {
      return expertise.map((e) => e.toString()).toList();
    }
    if (expertise is String) {
      return expertise.split(',').map((e) => e.trim()).toList();
    }
    return null;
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
      'userId': userId,
      'department': department,
      'title': title?.name,
      'officeNumber': officeNumber,
      'phone': phone,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'photoUrl': photoUrl,
      'expertise': expertise,
      'maxDefensesPerMonth': maxDefensesPerMonth,
      'isActive': isActive,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  // Getters pratiques
  String get fullName {
    final titlePrefix = title != null ? '${title!.abbreviation} ' : '';
    return '$titlePrefix$firstName $lastName';
  }

  String get shortName {
    return '$firstName ${lastName[0]}.';
  }

  String get formalName {
    final titlePrefix = title != null ? '${title!.displayName} ' : '';
    return '$titlePrefix$lastName $firstName';
  }

  String get departmentAndTitle {
    final titleStr = title != null ? ' (${title!.displayName})' : '';
    return '$department$titleStr';
  }

  String get contactInfo {
    final parts = <String>[];
    if (officeNumber != null) parts.add('Bureau: $officeNumber');
    if (phone != null) parts.add('Tél: $phone');
    if (email != null) parts.add('Email: $email');
    return parts.join(' • ');
  }

  String get expertiseText {
    if (expertise == null || expertise!.isEmpty) return 'Non spécifié';
    return expertise!.join(', ');
  }

  // Vérifications
  bool get hasPhoto => photoUrl != null && photoUrl!.isNotEmpty;
  bool get hasExpertise => expertise != null && expertise!.isNotEmpty;
  bool get hasContactInfo => phone != null || email != null || officeNumber != null;

  Professor copyWith({
    String? id,
    String? userId,
    String? department,
    ProfessorTitle? title,
    String? officeNumber,
    String? phone,
    String? email,
    String? firstName,
    String? lastName,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? expertise,
    int? maxDefensesPerMonth,
    bool? isActive,
  }) {
    return Professor(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      department: department ?? this.department,
      title: title ?? this.title,
      officeNumber: officeNumber ?? this.officeNumber,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      expertise: expertise ?? this.expertise,
      maxDefensesPerMonth: maxDefensesPerMonth ?? this.maxDefensesPerMonth,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() {
    return 'Professor(id: $id, name: "$fullName", department: $department)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Professor &&
            runtimeType == other.runtimeType &&
            id == other.id;
  }

  @override
  int get hashCode => id.hashCode;
}