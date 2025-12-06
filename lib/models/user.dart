import 'dart:convert';

enum UserRole {
  admin,
  professor,
  student,
  departmentHead,
  secretary;

  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Administrateur';
      case UserRole.professor:
        return 'Enseignant';
      case UserRole.student:
        return 'Étudiant';
      case UserRole.departmentHead:
        return 'Chef de département';
      case UserRole.secretary:
        return 'Secrétaire';
    }
  }

  String get abbreviation {
    switch (this) {
      case UserRole.admin:
        return 'ADM';
      case UserRole.professor:
        return 'PROF';
      case UserRole.student:
        return 'ETU';
      case UserRole.departmentHead:
        return 'CHEF';
      case UserRole.secretary:
        return 'SEC';
    }
  }

  bool get canManageUsers => this == UserRole.admin;
  bool get canManageSystem => this == UserRole.admin;
  bool get canManageDefenses => this == UserRole.admin || 
                               this == UserRole.professor || 
                               this == UserRole.departmentHead;
  bool get canViewAllData => this == UserRole.admin || 
                           this == UserRole.departmentHead || 
                           this == UserRole.secretary;
}

class User {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final UserRole role;
  final String? profilePictureUrl;
  final String? phone;
  final String? department;
  final String? title;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLoginAt;
  final bool isActive;
  final bool isEmailVerified;
  final List<String>? permissions;

  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.profilePictureUrl,
    this.phone,
    this.department,
    this.title,
    this.createdAt,
    this.updatedAt,
    this.lastLoginAt,
    this.isActive = true,
    this.isEmailVerified = false,
    this.permissions,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    try {
      return User(
        id: json['id']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        firstName: json['firstName']?.toString() ?? 
                  json['first_name']?.toString() ?? 
                  'Prénom',
        lastName: json['lastName']?.toString() ?? 
                 json['last_name']?.toString() ?? 
                 'Nom',
        role: _parseUserRole(json['role']),
        profilePictureUrl: json['profilePictureUrl']?.toString() ?? 
                         json['profile_picture_url']?.toString() ?? 
                         json['avatar']?.toString(),
        phone: json['phone']?.toString() ?? 
               json['phoneNumber']?.toString() ?? 
               json['phone_number']?.toString(),
        department: json['department']?.toString(),
        title: json['title']?.toString(),
        createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
        updatedAt: _parseDateTime(json['updatedAt'] ?? json['updated_at']),
        lastLoginAt: _parseDateTime(json['lastLoginAt'] ?? json['last_login_at']),
        isActive: json['isActive'] as bool? ?? 
                 json['is_active'] as bool? ?? 
                 true,
        isEmailVerified: json['isEmailVerified'] as bool? ?? 
                        json['is_email_verified'] as bool? ?? 
                        false,
        permissions: _parsePermissions(json['permissions']),
      );
    } catch (e) {
      throw FormatException('Erreur lors du parsing User: $e\nJSON: ${jsonEncode(json)}');
    }
  }

  static UserRole _parseUserRole(dynamic role) {
    if (role == null) return UserRole.student;
    
    final roleStr = role.toString().toLowerCase().trim();
    
    final Map<String, UserRole> roleMap = {
      'admin': UserRole.admin,
      'administrateur': UserRole.admin,
      'professor': UserRole.professor,
      'professeur': UserRole.professor,
      'enseignant': UserRole.professor,
      'student': UserRole.student,
      'etudiant': UserRole.student,
      'étudiant': UserRole.student,
      'departmenthead': UserRole.departmentHead,
      'department_head': UserRole.departmentHead,
      'chef de département': UserRole.departmentHead,
      'chef de departement': UserRole.departmentHead,
      'secretary': UserRole.secretary,
      'secretaire': UserRole.secretary,
    };
    
    return roleMap[roleStr] ?? UserRole.student;
  }

  static List<String>? _parsePermissions(dynamic permissions) {
    if (permissions == null) return null;
    if (permissions is List) {
      return permissions.map((e) => e.toString()).toList();
    }
    if (permissions is String) {
      return permissions.split(',').map((e) => e.trim()).toList();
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
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'role': role.name,
      'profilePictureUrl': profilePictureUrl,
      'phone': phone,
      'department': department,
      'title': title,
      'isActive': isActive,
      'isEmailVerified': isEmailVerified,
      'permissions': permissions,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      if (lastLoginAt != null) 'lastLoginAt': lastLoginAt!.toIso8601String(),
    };
  }

  // Getters pratiques
  String get fullName => '$firstName $lastName';
  
  String get formalName {
    final titlePrefix = title != null ? '$title ' : '';
    return '$titlePrefix$lastName $firstName';
  }

  String get initials {
    if (firstName.isNotEmpty && lastName.isNotEmpty) {
      return '${firstName[0].toUpperCase()}${lastName[0].toUpperCase()}';
    }
    return '??';
  }

  String get roleDisplay => role.displayName;
  
  String get roleAbbreviation => role.abbreviation;

  // Vérifications de rôle
  bool get isAdmin => role == UserRole.admin;
  bool get isProfessor => role == UserRole.professor;
  bool get isStudent => role == UserRole.student;
  bool get isDepartmentHead => role == UserRole.departmentHead;
  bool get isSecretary => role == UserRole.secretary;

  // Vérifications de permissions
  bool get canManageUsers => role.canManageUsers;
  bool get canManageSystem => role.canManageSystem;
  bool get canManageDefenses => role.canManageDefenses;
  bool get canViewAllData => role.canViewAllData;

  bool hasPermission(String permission) {
    if (permissions == null) return false;
    return permissions!.contains(permission);
  }

  // Vérifications d'état
  bool get hasProfilePicture => profilePictureUrl != null && profilePictureUrl!.isNotEmpty;
  
  bool get isVerified => isEmailVerified && isActive;

  // Pour l'UI
  String get displayInfo {
    final roleStr = role.displayName;
    final deptStr = department != null ? ' ($department)' : '';
    return '$roleStr$deptStr';
  }

  User copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    UserRole? role,
    String? profilePictureUrl,
    String? phone,
    String? department,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
    bool? isActive,
    bool? isEmailVerified,
    List<String>? permissions,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isActive: isActive ?? this.isActive,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      permissions: permissions ?? this.permissions,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, name: "$fullName", email: $email, role: ${role.displayName})';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is User &&
            runtimeType == other.runtimeType &&
            id == other.id;
  }

  @override
  int get hashCode => id.hashCode;
}