import '../../domain/entities/user_profile.dart';

class UserProfileDto {
  final String rut;
  final String nombre;
  final String correo;
  final String cargo;
  final String rol;
  final double sueldoBase;
  final bool isActive;
  final bool isDeleted;
  
  // Las fechas viajan serializadas en formato String ISO 8601
  final String fechaCreacion;
  final String creadoPorUserId;
  final String? fechaUltimaModificacion;
  final String? modificadoPorUserId;

  // Contraseña persistida
  final String password; 

  UserProfileDto({
    required this.rut,
    required this.nombre,
    required this.correo,
    required this.cargo,
    required this.rol,
    required this.sueldoBase,
    required this.isActive,
    required this.isDeleted,
    required this.fechaCreacion,
    required this.creadoPorUserId,
    this.fechaUltimaModificacion,
    this.modificadoPorUserId,
    required this.password, // <-- NUEVO
  });

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    return UserProfileDto(
      rut: json['rut'] as String,
      nombre: json['nombre'] as String,
      correo: json['correo'] as String,
      cargo: json['cargo'] as String,
      rol: json['rol'] as String,
      sueldoBase: (json['sueldoBase'] as num?)?.toDouble() ?? 0.0,
      isActive: json['isActive'] as bool? ?? true,
      isDeleted: json['isDeleted'] as bool? ?? false,
      fechaCreacion: json['fechaCreacion'] as String,
      creadoPorUserId: json['creadoPorUserId'] as String,
      fechaUltimaModificacion: json['fechaUltimaModificacion'] as String?,
      modificadoPorUserId: json['modificadoPorUserId'] as String?,
      password: json['password'] as String? ?? 'password123', // <-- NUEVO
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rut': rut,
      'nombre': nombre,
      'correo': correo,
      'cargo': cargo,
      'rol': rol,
      'sueldoBase': sueldoBase,
      'isActive': isActive,
      'isDeleted': isDeleted,
      'fechaCreacion': fechaCreacion,
      'creadoPorUserId': creadoPorUserId,
      'fechaUltimaModificacion': fechaUltimaModificacion,
      'modificadoPorUserId': modificadoPorUserId,
      'password': password, 
      'isAvailable': true,
      

    };
  }

  UserProfile toDomain() {
    return UserProfile(
      rut: rut,
      nombre: nombre,
      correo: correo,
      cargo: cargo,
      rol: rol,
      sueldoBase: sueldoBase,
      isActive: isActive,
      isDeleted: isDeleted,
      fechaCreacion: DateTime.parse(fechaCreacion),
      creadoPorUserId: creadoPorUserId,
      fechaUltimaModificacion: fechaUltimaModificacion != null 
          ? DateTime.parse(fechaUltimaModificacion!) 
          : null,
      modificadoPorUserId: modificadoPorUserId,
      password: password, 
    );
  }

  factory UserProfileDto.fromDomain(UserProfile domain) {
    return UserProfileDto(
      rut: domain.rut,
      nombre: domain.nombre,
      correo: domain.correo,
      cargo: domain.cargo,
      rol: domain.rol,
      sueldoBase: domain.sueldoBase,
      isActive: domain.isActive,
      isDeleted: domain.isDeleted,
      fechaCreacion: domain.fechaCreacion.toIso8601String(),
      creadoPorUserId: domain.creadoPorUserId,
      fechaUltimaModificacion: domain.fechaUltimaModificacion?.toIso8601String(),
      modificadoPorUserId: domain.modificadoPorUserId,
      password: domain.password, 
    );
  }
}