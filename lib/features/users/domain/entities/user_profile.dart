class UserProfile {
  final String rut;
  final String nombre;
  final String correo;
  final String cargo;
  final String rol;
  final double sueldoBase; 

  final bool isAvailable;

  
  final bool isActive;
  final bool isDeleted;

  // Campos para el Criterio de Auditoría
  final DateTime fechaCreacion;
  final String creadoPorUserId; 
  final DateTime? fechaUltimaModificacion;
  final String? modificadoPorUserId; 

  // Campo para la contraseña real
  final String password; 

  UserProfile({
    required this.rut,
    required this.nombre,
    required this.correo,
    required this.cargo,
    required this.rol,
    this.sueldoBase = 0.0, 
    this.isActive = true,   
    this.isDeleted = false, 
    required this.fechaCreacion,
    required this.creadoPorUserId,
    this.fechaUltimaModificacion,
    this.modificadoPorUserId,
    required this.password, 
    this.isAvailable = true,
  });

  UserProfile copyWith({
    String? nombre,
    String? correo,
    String? cargo,
    String? rol,
    double? sueldoBase, 
    bool? isActive,
    bool? isDeleted,
    bool? isAvailable,
    DateTime? fechaUltimaModificacion,
    String? modificadoPorUserId,
    String? password, 
  }) {
    return UserProfile(
      rut: rut, 
      nombre: nombre ?? this.nombre, 
      correo: correo ?? this.correo, 
      cargo: cargo ?? this.cargo,   
      rol: rol ?? this.rol,         
      sueldoBase: sueldoBase ?? this.sueldoBase,
      isAvailable: isAvailable ?? this.isAvailable, 
      isActive: isActive ?? this.isActive, 
      isDeleted: isDeleted ?? this.isDeleted, 
      fechaCreacion: fechaCreacion, 
      creadoPorUserId: creadoPorUserId, 
      fechaUltimaModificacion: fechaUltimaModificacion ?? this.fechaUltimaModificacion,
      modificadoPorUserId: modificadoPorUserId ?? this.modificadoPorUserId,
      password: password ?? this.password, 
    );
  }
}