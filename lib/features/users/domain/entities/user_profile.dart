class UserProfile {
  final String rut;
  final String nombre;
  final String correo;
  final String cargo;
  final String rol;
  
  // Banderas booleanas para borrado lógico y control de acceso del RF13
  final bool isActive;
  final bool isDeleted;

  UserProfile({
    required this.rut,
    required this.nombre,
    required this.correo,
    required this.cargo,
    required this.rol,
    this.isActive = true,   // Por defecto, un perfil nuevo entra activo al sistema
    this.isDeleted = false, // Por defecto, no está eliminado (borrado lógico)
  });
}