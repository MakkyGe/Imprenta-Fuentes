import '../entities/role_permission.dart';

abstract class PermissionsRepository {
  // Promete obtener la matriz de permisos actual para un rol específico
  Future<List<RolePermission>> getPermissionsByRole(String rol);

  // Promete actualizar un permiso en el backend (gatillando logs y auditoría en la capa Data)
  Future<void> updateRolePermission(RolePermission permission);

  /// Regla Crítica de Supervivencia (Inciso e del RF14):
  /// Promete verificar si un usuario es el ÚLTIMO Administrador Global activo.
  /// Quien implemente esto en Data debe devolver 'true' si es el último, 
  /// para que la UI o el caso de uso bloqueen su eliminación o rebaja de rol.
  Future<bool> isLastGlobalAdmin(String rut);
}