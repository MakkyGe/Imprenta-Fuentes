import '../../domain/entities/user_entity.dart';

class UserDto {
  final String id;
  final String rut;
  final String password;
  final String role;

  UserDto({
    required this.id,
    required this.rut,
    required this.password,
    required this.role,
  });

  // --- Traducir de JSON (Map) a DTO ---
  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['id'] as String,
      rut: json['rut'] as String,
      password: json['password'] as String,
      role: json['role'] as String,
    );
  }

  // --- Traducir de DTO a JSON (Map) ---
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rut': rut,
      'password': password,
      'role': role,
    };
  }

  // --- Traducir de DTO a Entidad de Dominio ---
  UserEntity toDomain() {
    return UserEntity(
      id: id,
      rut: rut,
      password: password,
      role: role,
    );
  }

  // --- Traducir de Entidad de Dominio a DTO ---
  factory UserDto.fromDomain(UserEntity domain) {
    return UserDto(
      id: domain.id,
      rut: domain.rut,
      password: domain.password,
      role: domain.role,
    );
  }
}