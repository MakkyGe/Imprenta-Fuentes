import '../entities/role_permission.dart';
import '../repositories/permissions_repository.dart';

class UpdateRolePermissionUseCase {
  final PermissionsRepository repository;

  UpdateRolePermissionUseCase(this.repository);

  Future<void> execute(RolePermission permission) async {
    if (permission.hasSecurityConflict()) {
      throw Exception('Conflicto de seguridad detectado: Combinación de permisos inválida o rol no autorizado.');
    }
    await repository.updateRolePermission(permission);
  }
}
