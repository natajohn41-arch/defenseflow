import 'dart:convert';
import 'package:flutter/material.dart';

enum StudentLevel {
  bachelor1,
  bachelor2,
  bachelor3,
  master1,
  master2,
  doctorate,
  other;

  String get displayName {
    switch (this) {
      case StudentLevel.bachelor1:
        return 'Licence 1';
      case StudentLevel.bachelor2:
        return 'Licence 2';
      case StudentLevel.bachelor3:
        return 'Licence 3';
      case StudentLevel.master1:
        return 'Master 1';
      case StudentLevel.master2:
        return 'Master 2';
      case StudentLevel.doctorate:
        return 'Doctorat';
      case StudentLevel.other:
        return 'Autre';
    }
  }

  String get abbreviation {
    switch (this) {
      case StudentLevel.bachelor1:
        return 'L1';
      case StudentLevel.bachelor2:
        return 'L2';
      case StudentLevel.bachelor3:
        return 'L3';
      case StudentLevel.master1:
        return 'M1';
      case StudentLevel.master2:
        return 'M2';
      case StudentLevel.doctorate:
        return 'PhD';
      case StudentLevel.other:
        return 'Autre';
    }
  }
}

class Student {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? studentNumber;
  final String? phone;
  final String? program;
  final StudentLevel? level;
  final int? promotionYear;
  final double? averageGrade;
  final String? profilePictureUrl;
  final String? supervisorId;
  final String? thesisId;
  final DateTime? birthDate;
  final String? address;
  final String? cin; // Carte d'identité nationale
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  const Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.studentNumber,
    this.phone,
    this.program,
    this.level,
    this.promotionYear,
    this.averageGrade,
    this.profilePictureUrl,
    this.supervisorId,
    this.thesisId,
    this.birthDate,
    this.address,
    this.cin,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    try {
      return Student(
        id: json['id']?.toString() ?? '',
        firstName: json['firstName']?.toString() ?? 
                  json['first_name']?.toString() ?? 
                  'Prénom',
        lastName: json['lastName']?.toString() ?? 
                 json['last_name']?.toString() ?? 
                 'Nom',
        email: json['email']?.toString() ?? 
               json['emailAddress']?.toString() ?? 
               json['email_address']?.toString() ?? 
               '',
        studentNumber: json['studentNumber']?.toString() ?? 
                      json['student_number']?.toString() ?? 
                      json['matricule']?.toString(),
        phone: json['phone']?.toString() ?? 
               json['phoneNumber']?.toString() ?? 
               json['phone_number']?.toString(),
        program: json['program']?.toString() ?? 
                json['filiere']?.toString() ?? 
                json['specialty']?.toString(),
        level: _parseLevel(json['level']),
        promotionYear: _parseInt(json['promotionYear'] ?? 
                                json['promotion_year'] ?? 
                                json['promotion']),
        averageGrade: _parseDouble(json['averageGrade'] ?? 
                                  json['average_grade'] ?? 
                                  json['moyenne']),
        profilePictureUrl: json['profilePictureUrl']?.toString() ?? 
                         json['profile_picture_url']?.toString() ?? 
                         json['avatar']?.toString(),
        supervisorId: json['supervisorId']?.toString() ?? 
                     json['supervisor_id']?.toString() ?? 
                     json['encadrantId']?.toString(),
        thesisId: json['thesisId']?.toString() ?? 
                 json['thesis_id']?.toString() ?? 
                 json['memoirId']?.toString(),
        birthDate: _parseDateTime(json['birthDate'] ?? 
                                 json['birth_date'] ?? 
                                 json['dateOfBirth']),
        address: json['address']?.toString() ?? 
                json['adresse']?.toString(),
        cin: json['cin']?.toString() ?? 
             json['cni']?.toString() ?? 
             json['idNumber']?.toString(),
        createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
        updatedAt: _parseDateTime(json['updatedAt'] ?? json['updated_at']),
        isActive: json['isActive'] as bool? ?? 
                 json['is_active'] as bool? ?? 
                 true,
      );
    } catch (e) {
      throw FormatException('Erreur lors du parsing Student: $e\nJSON: ${jsonEncode(json)}');
    }
  }

  static StudentLevel? _parseLevel(dynamic level) {
    if (level == null) return null;
    
    final levelStr = level.toString().toLowerCase().trim();
    
    final Map<String, StudentLevel> levelMap = {
      'bachelor1': StudentLevel.bachelor1,
      'bachelor2': StudentLevel.bachelor2,
      'bachelor3': StudentLevel.bachelor3,
      'master1': StudentLevel.master1,
      'master2': StudentLevel.master2,
      'doctorate': StudentLevel.doctorate,
      'phd': StudentLevel.doctorate,
      'l1': StudentLevel.bachelor1,
      'l2': StudentLevel.bachelor2,
      'l3': StudentLevel.bachelor3,
      'm1': StudentLevel.master1,
      'm2': StudentLevel.master2,
      'licence1': StudentLevel.bachelor1,
      'licence2': StudentLevel.bachelor2,
      'licence3': StudentLevel.bachelor3,
      'master1': StudentLevel.master1,
      'master2': StudentLevel.master2,
      'doctorat': StudentLevel.doctorate,
      'other': StudentLevel.other,
      'autre': StudentLevel.other,
    };
    
    return levelMap[levelStr];
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final cleanValue = value.replaceAll(',', '.');
      return double.tryParse(cleanValue);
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
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'studentNumber': studentNumber,
      'phone': phone,
      'program': program,
      'level': level?.name,
      'promotionYear': promotionYear,
      'averageGrade': averageGrade,
      'profilePictureUrl': profilePictureUrl,
      'supervisorId': supervisorId,
      'thesisId': thesisId,
      'birthDate': birthDate?.toIso8601String(),
      'address': address,
      'cin': cin,
      'isActive': isActive,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  // Getters pratiques
  String get fullName => '$firstName $lastName';
  
  String get formalName => '$lastName $firstName';
  
  String get levelDisplay => level?.displayName ?? 'Non spécifié';
  
  String get levelAbbreviation => level?.abbreviation ?? '--';
  
  String get averageGradeDisplay {
    if (averageGrade == null) return '--/20';
    return '${averageGrade!.toStringAsFixed(2)}/20';
  }

  String get promotionDisplay {
    if (promotionYear == null) return 'Promotion non spécifiée';
    return 'Promotion $promotionYear';
  }

  String get contactInfo {
    final parts = <String>[];
    if (email.isNotEmpty) parts.add('Email: $email');
    if (phone != null) parts.add('Tél: $phone');
    if (address != null) parts.add('Adresse: $address');
    return parts.join(' • ');
  }

  String? get age {
    if (birthDate == null) return null;
    final now = DateTime.now();
    int age = now.year - birthDate!.year;
    if (now.month < birthDate!.month || 
        (now.month == birthDate!.month && now.day < birthDate!.day)) {
      age--;
    }
    return '$age ans';
  }

  // Vérifications
  bool get hasProfilePicture => profilePictureUrl != null && profilePictureUrl!.isNotEmpty;
  
  bool get hasThesis => thesisId != null && thesisId!.isNotEmpty;
  
  bool get hasSupervisor => supervisorId != null && supervisorId!.isNotEmpty;
  
  bool get isEligibleForDefense {
    if (averageGrade == null) return false;
    if (level == StudentLevel.bachelor3 || level == StudentLevel.master2) {
      return averageGrade! >= 10.0; // Note minimale pour soutenance
    }
    return false;
  }

  // Pour les widgets UI
  Color get statusColor => isActive ? Colors.green : Colors.grey;
  
  String get statusText => isActive ? 'Actif' : 'Inactif';

  Student copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? studentNumber,
    String? phone,
    String? program,
    StudentLevel? level,
    int? promotionYear,
    double? averageGrade,
    String? profilePictureUrl,
    String? supervisorId,
    String? thesisId,
    DateTime? birthDate,
    String? address,
    String? cin,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return Student(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      studentNumber: studentNumber ?? this.studentNumber,
      phone: phone ?? this.phone,
      program: program ?? this.program,
      level: level ?? this.level,
      promotionYear: promotionYear ?? this.promotionYear,
      averageGrade: averageGrade ?? this.averageGrade,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      supervisorId: supervisorId ?? this.supervisorId,
      thesisId: thesisId ?? this.thesisId,
      birthDate: birthDate ?? this.birthDate,
      address: address ?? this.address,
      cin: cin ?? this.cin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() {
    return 'Student(id: $id, name: "$fullName", email: $email, level: ${level?.displayName})';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Student &&
            runtimeType == other.runtimeType &&
            id == other.id;
  }

  @override
  int get hashCode => id.hashCode;
}