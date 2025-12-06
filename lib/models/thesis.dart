import 'dart:convert';
import 'package:flutter/material.dart';

enum ThesisStatus {
  notStarted,
  inProgress,
  submitted,
  validated,
  correctionsRequested,
  rejected,
  defended,
  archived;

  String get displayName {
    switch (this) {
      case ThesisStatus.notStarted:
        return 'Non commencé';
      case ThesisStatus.inProgress:
        return 'En cours';
      case ThesisStatus.submitted:
        return 'Soumis';
      case ThesisStatus.validated:
        return 'Validé';
      case ThesisStatus.correctionsRequested:
        return 'Corrections demandées';
      case ThesisStatus.rejected:
        return 'Rejeté';
      case ThesisStatus.defended:
        return 'Soutenu';
      case ThesisStatus.archived:
        return 'Archivé';
    }
  }

  Color get color {
    switch (this) {
      case ThesisStatus.notStarted:
        return Colors.grey;
      case ThesisStatus.inProgress:
        return Colors.orange;
      case ThesisStatus.submitted:
        return Colors.blue;
      case ThesisStatus.validated:
        return Colors.green;
      case ThesisStatus.correctionsRequested:
        return Colors.amber;
      case ThesisStatus.rejected:
        return Colors.red;
      case ThesisStatus.defended:
        return Colors.purple;
      case ThesisStatus.archived:
        return Colors.brown;
    }
  }

  IconData get icon {
    switch (this) {
      case ThesisStatus.notStarted:
        return Icons.hourglass_empty;
      case ThesisStatus.inProgress:
        return Icons.edit;
      case ThesisStatus.submitted:
        return Icons.send;
      case ThesisStatus.validated:
        return Icons.check_circle;
      case ThesisStatus.correctionsRequested:
        return Icons.feedback;
      case ThesisStatus.rejected:
        return Icons.cancel;
      case ThesisStatus.defended:
        return Icons.school;
      case ThesisStatus.archived:
        return Icons.archive;
    }
  }

  bool get canBeModified {
    return this == ThesisStatus.notStarted || 
           this == ThesisStatus.inProgress ||
           this == ThesisStatus.correctionsRequested;
  }

  bool get isCompleted {
    return this == ThesisStatus.defended || 
           this == ThesisStatus.archived;
  }
}

enum ThesisType {
  bachelor,
  master,
  doctorate,
  researchPaper,
  other;

  String get displayName {
    switch (this) {
      case ThesisType.bachelor:
        return 'Licence';
      case ThesisType.master:
        return 'Master';
      case ThesisType.doctorate:
        return 'Doctorat';
      case ThesisType.researchPaper:
        return 'Article de recherche';
      case ThesisType.other:
        return 'Autre';
    }
  }
}

class Thesis {
  final String id;
  final String title;
  final String? subtitle;
  final String? abstract;
  final String? keywords;
  final ThesisStatus status;
  final ThesisType type;
  final String studentId;
  final String? supervisorId;
  final String? coSupervisorId;
  final String? fileUrl;
  final String? fileName;
  final int? fileSize; // en octets
  final String? fileType;
  final String? fileHash; // Pour vérifier l'intégrité
  final int? pageCount;
  final DateTime? submissionDeadline;
  final DateTime? submissionDate;
  final DateTime? defenseDate;
  final double? grade;
  final String? gradeComment;
  final String? notes;
  final List<String>? juryIds;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastModifiedAt;

  const Thesis({
    required this.id,
    required this.title,
    this.subtitle,
    this.abstract,
    this.keywords,
    required this.status,
    this.type = ThesisType.bachelor,
    required this.studentId,
    this.supervisorId,
    this.coSupervisorId,
    this.fileUrl,
    this.fileName,
    this.fileSize,
    this.fileType,
    this.fileHash,
    this.pageCount,
    this.submissionDeadline,
    this.submissionDate,
    this.defenseDate,
    this.grade,
    this.gradeComment,
    this.notes,
    this.juryIds,
    this.createdAt,
    this.updatedAt,
    this.lastModifiedAt,
  });

  factory Thesis.fromJson(Map<String, dynamic> json) {
    try {
      return Thesis(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? 'Titre non spécifié',
        subtitle: json['subtitle']?.toString(),
        abstract: json['abstract']?.toString() ?? 
                 json['resume']?.toString() ?? 
                 json['summary']?.toString(),
        keywords: json['keywords']?.toString(),
        status: _parseStatus(json['status']),
        type: _parseType(json['type']),
        studentId: json['studentId']?.toString() ?? 
                  json['student_id']?.toString() ?? '',
        supervisorId: json['supervisorId']?.toString() ?? 
                     json['supervisor_id']?.toString() ?? 
                     json['encadrantId']?.toString(),
        coSupervisorId: json['coSupervisorId']?.toString() ?? 
                       json['co_supervisor_id']?.toString(),
        fileUrl: json['fileUrl']?.toString() ?? 
                json['file_url']?.toString() ?? 
                json['documentUrl']?.toString(),
        fileName: json['fileName']?.toString() ?? 
                 json['file_name']?.toString(),
        fileSize: _parseInt(json['fileSize'] ?? json['file_size']),
        fileType: json['fileType']?.toString() ?? 
                 json['file_type']?.toString() ?? 
                 json['mimeType']?.toString(),
        fileHash: json['fileHash']?.toString() ?? 
                 json['file_hash']?.toString(),
        pageCount: _parseInt(json['pageCount'] ?? json['page_count']),
        submissionDeadline: _parseDateTime(json['submissionDeadline'] ?? 
                                          json['submission_deadline']),
        submissionDate: _parseDateTime(json['submissionDate'] ?? 
                                      json['submission_date']),
        defenseDate: _parseDateTime(json['defenseDate'] ?? 
                                   json['defense_date']),
        grade: _parseDouble(json['grade']),
        gradeComment: json['gradeComment']?.toString() ?? 
                     json['grade_comment']?.toString() ?? 
                     json['appreciation']?.toString(),
        notes: json['notes']?.toString() ?? 
               json['comment']?.toString(),
        juryIds: _parseList(json['juryIds'] ?? json['jury_ids']),
        createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
        updatedAt: _parseDateTime(json['updatedAt'] ?? json['updated_at']),
        lastModifiedAt: _parseDateTime(json['lastModifiedAt'] ?? 
                                      json['last_modified_at']),
      );
    } catch (e) {
      throw FormatException('Erreur lors du parsing Thesis: $e\nJSON: ${jsonEncode(json)}');
    }
  }

  static ThesisStatus _parseStatus(dynamic status) {
    if (status == null) return ThesisStatus.notStarted;
    
    final statusStr = status.toString().toLowerCase().trim();
    
    final Map<String, ThesisStatus> statusMap = {
      'notstarted': ThesisStatus.notStarted,
      'not_started': ThesisStatus.notStarted,
      'non commencé': ThesisStatus.notStarted,
      'inprogress': ThesisStatus.inProgress,
      'in_progress': ThesisStatus.inProgress,
      'en cours': ThesisStatus.inProgress,
      'submitted': ThesisStatus.submitted,
      'soumis': ThesisStatus.submitted,
      'validated': ThesisStatus.validated,
      'validé': ThesisStatus.validated,
      'valide': ThesisStatus.validated,
      'correctionsrequested': ThesisStatus.correctionsRequested,
      'corrections_requested': ThesisStatus.correctionsRequested,
      'corrections demandées': ThesisStatus.correctionsRequested,
      'rejected': ThesisStatus.rejected,
      'rejeté': ThesisStatus.rejected,
      'rejete': ThesisStatus.rejected,
      'defended': ThesisStatus.defended,
      'soutenu': ThesisStatus.defended,
      'archived': ThesisStatus.archived,
      'archivé': ThesisStatus.archived,
      'archive': ThesisStatus.archived,
    };
    
    return statusMap[statusStr] ?? ThesisStatus.notStarted;
  }

  static ThesisType _parseType(dynamic type) {
    if (type == null) return ThesisType.bachelor;
    
    final typeStr = type.toString().toLowerCase().trim();
    
    final Map<String, ThesisType> typeMap = {
      'bachelor': ThesisType.bachelor,
      'licence': ThesisType.bachelor,
      'master': ThesisType.master,
      'doctorate': ThesisType.doctorate,
      'doctorat': ThesisType.doctorate,
      'phd': ThesisType.doctorate,
      'researchpaper': ThesisType.researchPaper,
      'article': ThesisType.researchPaper,
      'other': ThesisType.other,
      'autre': ThesisType.other,
    };
    
    return typeMap[typeStr] ?? ThesisType.bachelor;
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

  static List<String>? _parseList(dynamic list) {
    if (list == null) return null;
    if (list is List) {
      return list.map((e) => e.toString()).toList();
    }
    if (list is String) {
      return list.split(',').map((e) => e.trim()).toList();
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'abstract': abstract,
      'keywords': keywords,
      'status': status.name,
      'type': type.name,
      'studentId': studentId,
      'supervisorId': supervisorId,
      'coSupervisorId': coSupervisorId,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'fileSize': fileSize,
      'fileType': fileType,
      'fileHash': fileHash,
      'pageCount': pageCount,
      'submissionDeadline': submissionDeadline?.toIso8601String(),
      'submissionDate': submissionDate?.toIso8601String(),
      'defenseDate': defenseDate?.toIso8601String(),
      'grade': grade,
      'gradeComment': gradeComment,
      'notes': notes,
      'juryIds': juryIds,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      if (lastModifiedAt != null) 'lastModifiedAt': lastModifiedAt!.toIso8601String(),
    };
  }

  // Getters pratiques
  String get typeDisplay => type.displayName;
  
  String get gradeDisplay {
    if (grade == null) return '--/20';
    return '${grade!.toStringAsFixed(2)}/20';
  }

  String get gradeShort {
    if (grade == null) return '--';
    return grade!.toStringAsFixed(1);
  }

  String get fileSizeDisplay {
    if (fileSize == null) return '--';
    if (fileSize! < 1024) return '${fileSize} octets';
    if (fileSize! < 1048576) return '${(fileSize! / 1024).toStringAsFixed(1)} Ko';
    return '${(fileSize! / 1048576).toStringAsFixed(1)} Mo';
  }

  String get keywordsDisplay {
    if (keywords == null || keywords!.isEmpty) return 'Aucun mot-clé';
    return keywords!;
  }

  List<String> get keywordsList {
    if (keywords == null) return [];
    return keywords!.split(',').map((e) => e.trim()).toList();
  }

  // Vérifications
  bool get hasFile => fileUrl != null && fileUrl!.isNotEmpty;
  
  bool get hasSupervisor => supervisorId != null && supervisorId!.isNotEmpty;
  
  bool get hasCoSupervisor => coSupervisorId != null && coSupervisorId!.isNotEmpty;
  
  bool get isSubmitted => submissionDate != null;
  
  bool get isDefended => defenseDate != null;
  
  bool get hasGrade => grade != null;
  
  bool get isLate {
    if (submissionDeadline == null || submissionDate == null) return false;
    return submissionDate!.isAfter(submissionDeadline!);
  }

  int? get daysUntilDeadline {
    if (submissionDeadline == null) return null;
    final now = DateTime.now();
    return submissionDeadline!.difference(now).inDays;
  }

  String get deadlineStatus {
    if (submissionDeadline == null) return 'Pas de deadline';
    final days = daysUntilDeadline;
    if (days == null) return 'Erreur calcul';
    if (days < 0) return 'En retard de ${-days} jour(s)';
    if (days == 0) return 'Aujourd\'hui';
    if (days <= 7) return '$days jour(s) restant(s)';
    return 'Échéance dans $days jours';
  }

  // Widgets UI
  Widget get statusChip {
    return Chip(
      label: Text(
        status.displayName,
        style: TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: status.color,
      visualDensity: VisualDensity.compact,
    );
  }

  Thesis copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? abstract,
    String? keywords,
    ThesisStatus? status,
    ThesisType? type,
    String? studentId,
    String? supervisorId,
    String? coSupervisorId,
    String? fileUrl,
    String? fileName,
    int? fileSize,
    String? fileType,
    String? fileHash,
    int? pageCount,
    DateTime? submissionDeadline,
    DateTime? submissionDate,
    DateTime? defenseDate,
    double? grade,
    String? gradeComment,
    String? notes,
    List<String>? juryIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastModifiedAt,
  }) {
    return Thesis(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      abstract: abstract ?? this.abstract,
      keywords: keywords ?? this.keywords,
      status: status ?? this.status,
      type: type ?? this.type,
      studentId: studentId ?? this.studentId,
      supervisorId: supervisorId ?? this.supervisorId,
      coSupervisorId: coSupervisorId ?? this.coSupervisorId,
      fileUrl: fileUrl ?? this.fileUrl,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      fileType: fileType ?? this.fileType,
      fileHash: fileHash ?? this.fileHash,
      pageCount: pageCount ?? this.pageCount,
      submissionDeadline: submissionDeadline ?? this.submissionDeadline,
      submissionDate: submissionDate ?? this.submissionDate,
      defenseDate: defenseDate ?? this.defenseDate,
      grade: grade ?? this.grade,
      gradeComment: gradeComment ?? this.gradeComment,
      notes: notes ?? this.notes,
      juryIds: juryIds ?? this.juryIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastModifiedAt: lastModifiedAt ?? this.lastModifiedAt,
    );
  }

  @override
  String toString() {
    return 'Thesis(id: $id, title: "$title", status: ${status.displayName}, student: $studentId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Thesis &&
            runtimeType == other.runtimeType &&
            id == other.id;
  }

  @override
  int get hashCode => id.hashCode;
}