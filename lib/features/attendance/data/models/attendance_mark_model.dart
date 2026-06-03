import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/attendance_mark.dart';

class AttendanceMarkModel extends AttendanceMark {
  AttendanceMarkModel({
    required super.id,
    required super.userId,
    required super.type,
    required super.timestamp,
    super.isSynchronized = false,
  });

  /// Crea una instancia del modelo desde un mapa de Firestore
  factory AttendanceMarkModel.fromJson(Map<String, dynamic> json, String documentId) {
    final typeString = json['type'] as String? ?? 'entrada';
    final type = MarkType.values.firstWhere(
      (e) => e.name == typeString,
      orElse: () => MarkType.entrada,
    );

    DateTime parsedTimestamp;
    final rawTimestamp = json['timestamp'];
    if (rawTimestamp is Timestamp) {
      parsedTimestamp = rawTimestamp.toDate();
    } else if (rawTimestamp is String) {
      parsedTimestamp = DateTime.tryParse(rawTimestamp) ?? DateTime.now();
    } else if (rawTimestamp is int) {
      parsedTimestamp = DateTime.fromMillisecondsSinceEpoch(rawTimestamp);
    } else {
      parsedTimestamp = DateTime.now();
    }

    return AttendanceMarkModel(
      id: documentId,
      userId: json['userId'] as String? ?? '',
      type: type,
      timestamp: parsedTimestamp,
      isSynchronized: json['isSynchronized'] as bool? ?? false,
    );
  }

  /// Convierte el modelo a un mapa compatible con Firestore
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'type': type.name,
      'timestamp': Timestamp.fromDate(timestamp),
      'isSynchronized': isSynchronized,
    };
  }

  /// Convierte el modelo a un mapa JSON plano para base de datos local (SQLite o SharedPreferences)
  Map<String, dynamic> toLocalJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'isSynchronized': isSynchronized,
    };
  }

  /// Crea una instancia del modelo desde un mapa JSON plano local
  factory AttendanceMarkModel.fromLocalJson(Map<String, dynamic> json) {
    final typeString = json['type'] as String? ?? 'entrada';
    final type = MarkType.values.firstWhere(
      (e) => e.name == typeString,
      orElse: () => MarkType.entrada,
    );

    return AttendanceMarkModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      type: type,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      isSynchronized: json['isSynchronized'] as bool? ?? false,
    );
  }

  /// Genera un modelo a partir de la entidad del dominio
  factory AttendanceMarkModel.fromEntity(AttendanceMark entity) {
    return AttendanceMarkModel(
      id: entity.id,
      userId: entity.userId,
      type: entity.type,
      timestamp: entity.timestamp,
      isSynchronized: entity.isSynchronized,
    );
  }
}
