import 'package:flutter/material.dart';
import 'dart:convert';

enum RoomStatus {
  available,
  occupied,
  maintenance,
  reserved,
  unavailable;

  String get displayName {
    switch (this) {
      case RoomStatus.available:
        return 'Disponible';
      case RoomStatus.occupied:
        return 'Occupée';
      case RoomStatus.maintenance:
        return 'En maintenance';
      case RoomStatus.reserved:
        return 'Réservée';
      case RoomStatus.unavailable:
        return 'Indisponible';
    }
  }

  Color get color {
    switch (this) {
      case RoomStatus.available:
        return Colors.green;
      case RoomStatus.occupied:
        return Colors.red;
      case RoomStatus.maintenance:
        return Colors.orange;
      case RoomStatus.reserved:
        return Colors.blue;
      case RoomStatus.unavailable:
        return Colors.grey;
    }
  }

  IconData get icon {
    switch (this) {
      case RoomStatus.available:
        return Icons.check_circle;
      case RoomStatus.occupied:
        return Icons.cancel;
      case RoomStatus.maintenance:
        return Icons.build;
      case RoomStatus.reserved:
        return Icons.calendar_today;
      case RoomStatus.unavailable:
        return Icons.block;
    }
  }
}

enum RoomType {
  classroom,
  amphitheater,
  meetingRoom,
  computerLab,
  libraryRoom,
  other;

  String get displayName {
    switch (this) {
      case RoomType.classroom:
        return 'Salle de classe';
      case RoomType.amphitheater:
        return 'Amphithéâtre';
      case RoomType.meetingRoom:
        return 'Salle de réunion';
      case RoomType.computerLab:
        return 'Salle informatique';
      case RoomType.libraryRoom:
        return 'Salle de bibliothèque';
      case RoomType.other:
        return 'Autre';
    }
  }

  IconData get icon {
    switch (this) {
      case RoomType.classroom:
        return Icons.school;
      case RoomType.amphitheater:
        return Icons.theaters;
      case RoomType.meetingRoom:
        return Icons.meeting_room;
      case RoomType.computerLab:
        return Icons.computer;
      case RoomType.libraryRoom:
        return Icons.menu_book;
      case RoomType.other:
        return Icons.room;
    }
  }
}

class Room {
  final String id;
  final String name;
  final String building;
  final RoomType type;
  final int capacity;
  final List<String> equipment;
  final RoomStatus status;
  final String? photoUrl;
  final String? description;
  final String? floor;
  final double? area; // en m²
  final List<String>? features;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Room({
    required this.id,
    required this.name,
    required this.building,
    this.type = RoomType.classroom,
    required this.capacity,
    this.equipment = const [],
    this.status = RoomStatus.available,
    this.photoUrl,
    this.description,
    this.floor,
    this.area,
    this.features,
    this.createdAt,
    this.updatedAt,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    try {
      return Room(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Salle sans nom',
        building: json['building']?.toString() ?? 'Bâtiment principal',
        type: _parseType(json['type']),
        capacity: (json['capacity'] as int?) ?? 20,
        equipment: _parseList(json['equipment']),
        status: _parseStatus(json['status'] ?? json['isAvailable']),
        photoUrl: json['photoUrl']?.toString() ?? 
                  json['photo_url']?.toString() ?? 
                  json['image']?.toString(),
        description: json['description']?.toString(),
        floor: json['floor']?.toString() ?? 
               json['etage']?.toString(),
        area: _parseDouble(json['area'] ?? json['surface']),
        features: _parseList(json['features']),
        createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
        updatedAt: _parseDateTime(json['updatedAt'] ?? json['updated_at']),
      );
    } catch (e) {
      throw FormatException('Erreur lors du parsing Room: $e\nJSON: ${jsonEncode(json)}');
    }
  }

  static RoomType _parseType(dynamic type) {
    if (type == null) return RoomType.classroom;
    
    final typeStr = type.toString().toLowerCase().trim();
    
    final Map<String, RoomType> typeMap = {
      'classroom': RoomType.classroom,
      'salle de classe': RoomType.classroom,
      'amphitheater': RoomType.amphitheater,
      'amphithéâtre': RoomType.amphitheater,
      'amphitheatre': RoomType.amphitheater,
      'meeting room': RoomType.meetingRoom,
      'salle de réunion': RoomType.meetingRoom,
      'computer lab': RoomType.computerLab,
      'salle informatique': RoomType.computerLab,
      'library room': RoomType.libraryRoom,
      'salle de bibliothèque': RoomType.libraryRoom,
      'other': RoomType.other,
      'autre': RoomType.other,
    };
    
    return typeMap[typeStr] ?? RoomType.classroom;
  }

  static RoomStatus _parseStatus(dynamic status) {
    if (status == null) return RoomStatus.available;
    
    if (status is bool) {
      return status ? RoomStatus.available : RoomStatus.occupied;
    }
    
    final statusStr = status.toString().toLowerCase().trim();
    
    final Map<String, RoomStatus> statusMap = {
      'available': RoomStatus.available,
      'disponible': RoomStatus.available,
      'true': RoomStatus.available,
      'occupied': RoomStatus.occupied,
      'occupée': RoomStatus.occupied,
      'occupee': RoomStatus.occupied,
      'false': RoomStatus.occupied,
      'maintenance': RoomStatus.maintenance,
      'en maintenance': RoomStatus.maintenance,
      'reserved': RoomStatus.reserved,
      'réservée': RoomStatus.reserved,
      'reservee': RoomStatus.reserved,
      'unavailable': RoomStatus.unavailable,
      'indisponible': RoomStatus.unavailable,
    };
    
    return statusMap[statusStr] ?? RoomStatus.available;
  }

  static List<String> _parseList(dynamic list) {
    if (list == null) return [];
    if (list is List) {
      return list.map((e) => e.toString()).toList();
    }
    if (list is String) {
      return list.split(',').map((e) => e.trim()).toList();
    }
    return [];
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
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
      'name': name,
      'building': building,
      'type': type.name,
      'capacity': capacity,
      'equipment': equipment,
      'status': status.name,
      'photoUrl': photoUrl,
      'description': description,
      'floor': floor,
      'area': area,
      'features': features,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  // Getters pratiques
  String get fullName => '$building - $name';
  
  String get location {
    final floorStr = floor != null ? ' ($floor)' : '';
    return '$building$floorStr';
  }

  String get capacityText => '$capacity places';
  
  String get areaText => area != null ? '${area!.toStringAsFixed(1)} m²' : 'Surface non spécifiée';
  
  String get equipmentText => equipment.isNotEmpty ? equipment.join(', ') : 'Aucun équipement';
  
  String get featuresText => features != null && features!.isNotEmpty 
      ? features!.join(', ') 
      : 'Aucune caractéristique spéciale';

  bool get hasPhoto => photoUrl != null && photoUrl!.isNotEmpty;
  
  bool get isAvailable => status == RoomStatus.available;
  
  bool get canBeBooked => status == RoomStatus.available || status == RoomStatus.reserved;

  // Vérification d'équipement
  bool hasEquipment(String equipmentName) => equipment.contains(equipmentName);
  
  bool hasAllEquipment(List<String> requiredEquipment) {
    return requiredEquipment.every((item) => equipment.contains(item));
  }

  // Vérification de capacité
  bool canAccommodate(int attendees) => capacity >= attendees;

  // Chip Widgets pour l'UI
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

  Widget get typeChip {
    return Chip(
      avatar: Icon(type.icon, size: 16),
      label: Text(type.displayName),
      visualDensity: VisualDensity.compact,
    );
  }

  List<Widget> get equipmentChips {
    return equipment.map((item) {
      return Container(
        margin: const EdgeInsets.only(right: 4, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          item,
          style: const TextStyle(fontSize: 10, color: Colors.blue),
        ),
      );
    }).toList();
  }

  Room copyWith({
    String? id,
    String? name,
    String? building,
    RoomType? type,
    int? capacity,
    List<String>? equipment,
    RoomStatus? status,
    String? photoUrl,
    String? description,
    String? floor,
    double? area,
    List<String>? features,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Room(
      id: id ?? this.id,
      name: name ?? this.name,
      building: building ?? this.building,
      type: type ?? this.type,
      capacity: capacity ?? this.capacity,
      equipment: equipment ?? this.equipment,
      status: status ?? this.status,
      photoUrl: photoUrl ?? this.photoUrl,
      description: description ?? this.description,
      floor: floor ?? this.floor,
      area: area ?? this.area,
      features: features ?? this.features,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Room(id: $id, name: "$fullName", capacity: $capacity, status: ${status.displayName})';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Room &&
            runtimeType == other.runtimeType &&
            id == other.id;
  }

  @override
  int get hashCode => id.hashCode;
}