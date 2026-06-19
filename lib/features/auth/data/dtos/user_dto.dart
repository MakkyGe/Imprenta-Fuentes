import '../../domain/entities/user_entity.dart';

class UserDto {
  final String id;
  final String rut;
  final String password;
  final String nombre;
  final String role;
  final bool isActive;

  UserDto({
    required this.id,
    required this.rut,
    required this.password,
    required this.nombre,
    required this.role,
    required this.isActive,
  });

  
  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['id'] as String,
      rut: json['rut'] as String,
      password: json['password'] as String,
      nombre: json['nombre'] as String? ?? 'Usuario',
      role: json['role'] as String,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rut': rut,
      'password': password,
      'role': role,
      'isActive': isActive,
    };
  }

  
  UserEntity toDomain() {
    return UserEntity(
      id: id,
      rut: rut,
      nombre: nombre,
      password: password,
      role: role,
      isActive: isActive,
    );
  }

  
  factory UserDto.fromDomain(UserEntity domain) {
    return UserDto(
      id: domain.id,
      rut: domain.rut,
      password: domain.password,
      nombre: domain.nombre,
      role: domain.role,
      isActive: domain.isActive,
    );
  }
}