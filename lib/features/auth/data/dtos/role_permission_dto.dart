import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:imprenta_fuentes/features/security/domain/entities/role_permission.dart';
class RolePermissionDto {
  final String rol;
  final String modulo;
  final bool canCreate;
  final bool canRead;
  final bool canUpdate;
  final bool canDelete;
  final DateTime? updatedAt;

  RolePermissionDto({
    required this.rol,
    required this.modulo,
    required this.canCreate,
    required this.canRead,
    required this.canUpdate,
    required this.canDelete,
    this.updatedAt,
  });

  // --- Traducir de JSON (Map de Firestore) a DTO ---
  factory RolePermissionDto.fromJson(Map<String, dynamic> json) {
    return RolePermissionDto(
      rol: json['rol'] as String? ?? '',
      modulo: json['modulo'] as String? ?? '',
      canCreate: json['canCreate'] as bool? ?? false,
      canRead: json['canRead'] as bool? ?? false,
      canUpdate: json['canUpdate'] as bool? ?? false,
      canDelete: json['canDelete'] as bool? ?? false,
      // 🔥 Mantenemos la conversión segura del Timestamp de Firebase
      updatedAt: json['updatedAt'] != null 
          ? (json['updatedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  // --- Traducir de DTO a JSON (Map para guardar) ---
  Map<String, dynamic> toJson() {
    return {
      'rol': rol,
      'modulo': modulo,
      'canCreate': canCreate,
      'canRead': canRead,
      'canUpdate': canUpdate,
      'canDelete': canDelete,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  // --- Traducir de DTO a Entidad de Dominio ---
  RolePermission toDomain() {
    return RolePermission(
      rol: rol,
      modulo: modulo,
      canCreate: canCreate,
      canRead: canRead,
      canUpdate: canUpdate,
      canDelete: canDelete,
    );
  }

  // --- Traducir de Entidad de Dominio a DTO ---
  factory RolePermissionDto.fromDomain(RolePermission domain) {
    return RolePermissionDto(
      rol: domain.rol,
      modulo: domain.modulo,
      canCreate: domain.canCreate,
      canRead: domain.canRead,
      canUpdate: domain.canUpdate,
      canDelete: domain.canDelete,
      updatedAt: DateTime.now(), // Se le asigna la fecha actual al instanciar desde el dominio para guardar
    );
  }
}