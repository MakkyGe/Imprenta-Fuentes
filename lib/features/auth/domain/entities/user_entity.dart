class UserEntity {
  final String id;
  final String rut;
  final String password;
  final String role; // "Administrador", "Jefe", "Operario"
  final bool isActive;

  UserEntity({
    required this.id,
    required this.rut,
    required this.password,
    required this.role,
    required this.isActive,
  });
}