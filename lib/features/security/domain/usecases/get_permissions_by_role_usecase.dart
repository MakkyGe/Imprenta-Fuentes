import '../entities/role_permission.dart';
import '../repositories/permissions_repository.dart';

class GetPermissionsByRoleUseCase {
  final PermissionsRepository repository;

  GetPermissionsByRoleUseCase(this.repository);

  Future<List<RolePermission>> execute(String role) async {
    return await repository.getPermissionsByRole(role);
  }
}
