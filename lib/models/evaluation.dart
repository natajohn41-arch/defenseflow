import 'dart:convert';

class Evaluation {
  final String id;
  final String defenseId;
  final String professorId;
  final double? grade;
  final String? comments;
  final Map<String, dynamic>? criteria;
  final DateTime? evaluatedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Related data (peuvent être chargées séparément)
  final String? professorName;
  final String? professorEmail;
  
  const Evaluation({
    required this.id,
    required this.defenseId,
    required this.professorId,
    this.grade,
    this.comments,
    this.criteria,
    this.evaluatedAt,
    this.createdAt,
    this.updatedAt,
    this.professorName,
    this.professorEmail,
  });
  
  factory Evaluation.fromJson(Map<String, dynamic> json) {
    try {
      return Evaluation(
        id: json['id']?.toString() ?? '',
        defenseId: json['defenseId']?.toString() ?? 
                   json['defense_id']?.toString() ?? '',
        professorId: json['professorId']?.toString() ?? 
                     json['professor_id']?.toString() ?? '',
        grade: _parseDouble(json['grade']),
        comments: json['comments']?.toString() ?? 
                  json['comment']?.toString(),
        criteria: _parseCriteria(json['criteria']),
        evaluatedAt: _parseDateTime(json['evaluatedAt'] ?? json['evaluated_at']),
        createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
        updatedAt: _parseDateTime(json['updatedAt'] ?? json['updated_at']),
        professorName: json['professorName']?.toString() ?? 
                       json['professor_name']?.toString(),
        professorEmail: json['professorEmail']?.toString() ?? 
                        json['professor_email']?.toString(),
      );
    } catch (e) {
      throw FormatException('Erreur lors du parsing Evaluation: $e\nJSON: ${jsonEncode(json)}');
    }
  }
  
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed != null) return parsed;
      // Gestion des formats comme "15,5" ou "15.5/20"
      final cleanValue = value
          .replaceAll(',', '.')
          .replaceAll(RegExp(r'[^0-9.]'), '');
      return double.tryParse(cleanValue);
    }
    return null;
  }
  
  static Map<String, dynamic>? _parseCriteria(dynamic criteria) {
    if (criteria == null) return null;
    if (criteria is Map<String, dynamic>) return criteria;
    if (criteria is Map) {
      return Map<String, dynamic>.from(criteria);
    }
    if (criteria is String) {
      try {
        return Map<String, dynamic>.from(jsonDecode(criteria));
      } catch (_) {
        return null;
      }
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
      'defenseId': defenseId,
      'professorId': professorId,
      'grade': grade,
      'comments': comments,
      'criteria': criteria,
      if (evaluatedAt != null) 'evaluatedAt': evaluatedAt!.toIso8601String(),
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }
  
  // Getter pour vérifier si l'évaluation est complète
  bool get isEvaluated => grade != null && grade! >= 0;
  
  // Getter pour le statut de l'évaluation
  String get status {
    if (grade == null) return 'En attente';
    if (grade! < 0) return 'Incomplète';
    return 'Évaluée';
  }
  
  // Formatage de la note
  String get gradeDisplay {
    if (grade == null) return '--/20';
    if (grade! < 0) return '--/20';
    return '${grade!.toStringAsFixed(2)}/20';
  }
  
  // Formatage court pour les listes
  String get gradeShort {
    if (grade == null) return '--';
    if (grade! < 0) return '--';
    return grade!.toStringAsFixed(1);
  }
  
  // Vérifie si la note est valide (entre 0 et 20)
  bool get isValidGrade => grade != null && grade! >= 0 && grade! <= 20;
  
  // Calcule la note basée sur les critères si disponible
  double? get calculatedGrade {
    if (criteria == null || criteria!.isEmpty) return grade;
    
    try {
      double total = 0;
      int count = 0;
      
      criteria!.forEach((key, value) {
        if (value is num) {
          total += value.toDouble();
          count++;
        }
      });
      
      return count > 0 ? total / count : grade;
    } catch (_) {
      return grade;
    }
  }
  
  Evaluation copyWith({
    String? id,
    String? defenseId,
    String? professorId,
    double? grade,
    String? comments,
    Map<String, dynamic>? criteria,
    DateTime? evaluatedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? professorName,
    String? professorEmail,
  }) {
    return Evaluation(
      id: id ?? this.id,
      defenseId: defenseId ?? this.defenseId,
      professorId: professorId ?? this.professorId,
      grade: grade ?? this.grade,
      comments: comments ?? this.comments,
      criteria: criteria ?? this.criteria,
      evaluatedAt: evaluatedAt ?? this.evaluatedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      professorName: professorName ?? this.professorName,
      professorEmail: professorEmail ?? this.professorEmail,
    );
  }
  
  @override
  String toString() {
    return 'Evaluation(id: $id, defense: $defenseId, professor: $professorId, grade: $gradeDisplay)';
  }
  
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Evaluation &&
            runtimeType == other.runtimeType &&
            id == other.id;
  }
  
  @override
  int get hashCode => id.hashCode;
}