import '../entities/role_permission.dart';

abstract class PermissionsRepository {
  
  Future<List<RolePermission>> getPermissionsByRole(String rol);

  
  Future<void> updateRolePermission(RolePermission permission);

  
  Future<bool> isLastGlobalAdmin(String rut);
}